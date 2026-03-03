#!/usr/bin/env elixir

# Run with: elixir audit_db.exs [project_root]
# Example: elixir audit_db.exs /path/to/phoenix/project

Mix.install([
  {:jason, "~> 1.4"},
  {:yaml_elixir, "~> 2.9"}
])

defmodule DBAuditor do
  @moduledoc """
  Audit database configuration and Docker Compose setup for Phoenix projects.
  """

  defmodule ConfigInfo do
    defstruct [
      :filename,
      :repo_name,
      :username,
      :password,
      :hostname,
      :database,
      :port,
      :exists
    ]
  end

  defmodule ComposeInfo do
    defstruct [
      :filename,
      :exists,
      :postgres_service,
      :pgadmin_service,
      :postgres_image,
      :postgres_port,
      :pgadmin_port,
      :networks,
      :volumes
    ]
  end

  defmodule EnvInfo do
    defstruct [
      :filename,
      :exists,
      :variables
    ]
  end

  defmodule AuditResults do
    defstruct [
      :config_files,
      :compose_files,
      :env_files,
      :mismatches,
      :recommendations
    ]
  end

  def read_config_file(file_path) do
    if not File.exists?(file_path) do
      %ConfigInfo{filename: file_path, exists: false}
    else
      content = File.read!(file_path)
      extract_db_config(content, file_path)
    end
  end

  defp extract_db_config(content, filename) do
    repo_name = extract_repo_name(content)

    config = %{
      username: extract_config_value(content, ~r/username:\s*["']?([^"'\s,]+)/),
      password: extract_config_value(content, ~r/password:\s*["']?([^"'\s,]+)/),
      hostname: extract_config_value(content, ~r/hostname:\s*["']?([^"'\s,]+)/),
      database: extract_config_value(content, ~r/database:\s*["']?([^"'\s,]+)/),
      port: extract_config_value(content, ~r/port:\s*(\d+)/)
    }

    %ConfigInfo{
      filename: filename,
      repo_name: repo_name,
      username: config[:username],
      password: config[:password] && "(configured)",
      hostname: config[:hostname],
      database: config[:database],
      port: config[:port] || "5432",
      exists: true
    }
  end

  defp extract_repo_name(content) do
    case Regex.run(~r/config\s+:(\w+),\s+\w+\.Repo/, content) do
      [_, name] -> ":#{name}.Repo"
      _ -> "unknown"
    end
  end

  defp extract_config_value(content, pattern) do
    case Regex.run(pattern, content) do
      [_, value] -> value
      _ -> nil
    end
  end

  def read_compose_file(file_path) do
    if not File.exists?(file_path) do
      %ComposeInfo{filename: file_path, exists: false}
    else
      content = File.read!(file_path)
      parse_compose(content, file_path)
    end
  end

  defp parse_compose(content, filename) do
    {:ok, yaml} = YamlElixir.read_from_string(content)

    services = yaml["services"] || %{}

    postgres_service = find_postgres_service(services)
    pgadmin_service = find_pgadmin_service(services)

    %ComposeInfo{
      filename: filename,
      exists: true,
      postgres_service: postgres_service,
      pgadmin_service: pgadmin_service,
      postgres_image: get_postgres_image(postgres_service),
      postgres_port: get_service_port(postgres_service),
      pgadmin_port: get_pgadmin_port(pgadmin_service),
      networks: yaml["networks"] != nil,
      volumes: yaml["volumes"] != nil
    }
  end

  defp find_postgres_service(services) do
    Enum.find_value(services, nil, fn {name, config} ->
      if is_map(config) and config["image"] do
        image = config["image"]

        if String.contains?(image, "postgres") or String.contains?(image, "postgis") do
          %{name: name, config: config}
        end
      end
    end)
  end

  defp find_pgadmin_service(services) do
    Enum.find_value(services, nil, fn {name, config} ->
      if is_map(config) and config["image"] do
        image = config["image"]

        if String.contains?(image, "pgadmin") do
          %{name: name, config: config}
        end
      end
    end)
  end

  defp get_postgres_image(nil), do: nil

  defp get_postgres_image(service) do
    service[:config]["image"]
  end

  defp get_service_port(nil), do: nil

  defp get_service_port(service) do
    ports = service[:config]["ports"] || []

    Enum.map(ports, fn port ->
      case String.split(port, ":") do
        [host, _container] -> host
        [_single] -> "5432"
      end
    end)
    |> Enum.first()
  end

  defp get_pgadmin_port(nil), do: nil

  defp get_pgadmin_port(service) do
    ports = service[:config]["ports"] || []

    Enum.map(ports, fn port ->
      case String.split(port, ":") do
        [host, _container] -> host
        [_single] -> "80"
      end
    end)
    |> Enum.first()
  end

  def read_env_file(file_path) do
    if not File.exists?(file_path) do
      %EnvInfo{filename: file_path, exists: false, variables: %{}}
    else
      content = File.read!(file_path)
      variables = parse_env_file(content)
      %EnvInfo{filename: file_path, exists: true, variables: variables}
    end
  end

  defp parse_env_file(content) do
    content
    |> String.split("\n")
    |> Enum.reject(fn line ->
      line = String.trim(line)
      line == "" or String.starts_with?(line, "#")
    end)
    |> Enum.reduce(%{}, fn line, acc ->
      case String.split(line, "=", parts: 2) do
        [key, value] -> Map.put(acc, String.trim(key), String.trim(value))
        _ -> acc
      end
    end)
  end

  def find_compose_files(root) do
    patterns = [
      "docker-compose.yml",
      "docker-compose.dev.yml",
      "docker-compose.test.yml",
      "docker-compose.prod.yml",
      "compose.yml",
      "compose.dev.yml"
    ]

    patterns
    |> Enum.map(fn pattern -> Path.join(root, pattern) end)
    |> Enum.filter(&File.exists?/1)
  end

  def find_env_files(root) do
    patterns = [".env", ".env.example", ".envrc", ".env.local"]

    patterns
    |> Enum.map(fn pattern -> Path.join(root, pattern) end)
    |> Enum.filter(&File.exists?/1)
  end

  def identify_mismatches(config_files, compose_files, env_files) do
    mismatches = []

    # Get primary config (dev.exs)
    dev_config =
      Enum.find(config_files, fn c ->
        String.ends_with?(c.filename, "dev.exs") and c.exists
      end)

    # Get primary compose file
    compose =
      Enum.find(compose_files, fn c ->
        String.contains?(c.filename, "dev") or
          c.filename |> String.ends_with?("docker-compose.yml")
      end)

    # Get env file
    env = Enum.find(env_files, & &1.exists)

    if dev_config && dev_config.exists do
      # Check if hostname matches docker service name
      if compose && compose.exists && compose.postgres_service do
        if dev_config.hostname == "localhost" do
          # This is OK for local dev, but note it
          mismatches.push(
            {:info, "Phoenix config uses 'localhost' - works for local dev with Docker"}
          )
        end
      end

      # Check for missing postgres service
      if not compose || not compose.exists do
        mismatches ++
          [{:error, "No docker-compose file found - PostgreSQL container not configured"}]
      else
        if not compose.postgres_service do
          mismatches ++ [{:error, "No PostgreSQL service in docker-compose"}]
        else
          # Check image version
          if compose.postgres_image do
            if not String.contains?(compose.postgres_image, "18") do
              mismatches ++
                [{:warning, "PostgreSQL image is not version 18: #{compose.postgres_image}"}]
            end
          end
        end

        # Check for pgAdmin
        if not compose.pgadmin_service do
          mismatches ++ [{:info, "pgAdmin not configured - no database GUI available"}]
        end
      end

      # Check credential sync
      if env && env.exists do
        env_user = env.variables["POSTGRES_USER"]
        env_pass = env.variables["POSTGRES_PASSWORD"]
        env_db = env.variables["POSTGRES_DB"]

        if env_user && dev_config.username && env_user != dev_config.username do
          mismatches ++
            [
              {:warning,
               "Username mismatch: .env has '#{env_user}', config has '#{dev_config.username}'"}
            ]
        end

        if env_db && dev_config.database && env_db != dev_config.database do
          mismatches ++
            [
              {:warning,
               "Database name mismatch: .env has '#{env_db}', config has '#{dev_config.database}'"}
            ]
        end
      else
        if dev_config.password do
          mismatches ++ [{:info, "No .env file - credentials stored in config file"}]
        end
      end
    end

    mismatches
  end

  def generate_recommendations(mismatches, config_files, compose_files, env_files) do
    recommendations = []

    dev_config =
      Enum.find(config_files, fn c ->
        String.ends_with?(c.filename, "dev.exs") and c.exists
      end)

    compose = Enum.find(compose_files, fn c -> true end)
    env = Enum.find(env_files, & &1.exists)

    # Always recommend PostgreSQL 18 + pgAdmin if not present
    if not compose || not compose.exists || not compose.postgres_service do
      recommendations ++ ["Create docker-compose file with PostgreSQL 18 Alpine"]
    end

    if not compose || not compose.pgadmin_service do
      recommendations ++ ["Add pgAdmin4 container for database management"]
    end

    # Recommend .env file if credentials in config
    if dev_config && dev_config.password && (not env || not env.exists) do
      recommendations ++ ["Move credentials to .env file for security"]
    end

    # Recommend version update if not PostgreSQL 18
    if compose && compose.postgres_image && not String.contains?(compose.postgres_image, "18") do
      recommendations ++ ["Upgrade PostgreSQL to version 18 Alpine"]
    end

    recommendations
  end

  def print_report(%AuditResults{} = results) do
    IO.puts("\n" <> String.duplicate("=", 70))
    IO.puts("DATABASE SETUP AUDIT REPORT")
    IO.puts(String.duplicate("=", 70))

    IO.puts("\n📄 PHOENIX CONFIG FILES")
    IO.puts(String.duplicate("-", 50))

    if length(results.config_files) > 0 do
      Enum.each(results.config_files, fn config ->
        if config.exists do
          IO.puts("  ✓ #{config.filename}")
          IO.puts("    Repo: #{config.repo_name}")
          IO.puts("    Host: #{config.hostname || "not set"}")
          IO.puts("    DB:   #{config.database || "not set"}")
          IO.puts("    Port: #{config.port || "5432"}")
          IO.puts("    User: #{config.username || "not set"}")
        else
          IO.puts("  ✗ #{config.filename} (not found)")
        end

        IO.puts("")
      end)
    else
      IO.puts("  (no config files scanned)")
    end

    IO.puts("\n🐳 DOCKER COMPOSE FILES")
    IO.puts(String.duplicate("-", 50))

    if length(results.compose_files) > 0 do
      Enum.each(results.compose_files, fn compose ->
        if compose.exists do
          IO.puts("  ✓ #{compose.filename}")

          if compose.postgres_service do
            IO.puts("    PostgreSQL: ✓ (#{compose.postgres_service.name})")
            IO.puts("      Image: #{compose.postgres_image || "not set"}")
            IO.puts("      Port:  #{compose.postgres_port || "5432"}")
          else
            IO.puts("    PostgreSQL: ✗ (not configured)")
          end

          if compose.pgadmin_service do
            IO.puts("    pgAdmin:    ✓ (#{compose.pgadmin_service.name})")
            IO.puts("      Port:  #{compose.pgadmin_port || "5050"}")
          else
            IO.puts("    pgAdmin:    ✗ (not configured)")
          end

          IO.puts("    Networks:   #{if compose.networks, do: "✓", else: "✗"}")
          IO.puts("    Volumes:    #{if compose.volumes, do: "✓", else: "✗"}")
        else
          IO.puts("  ✗ #{compose.filename} (not found)")
        end

        IO.puts("")
      end)
    else
      IO.puts("  (no compose files found)")
    end

    IO.puts("\n🔐 ENVIRONMENT FILES")
    IO.puts(String.duplicate("-", 50))

    if length(results.env_files) > 0 do
      Enum.each(results.env_files, fn env ->
        if env.exists do
          IO.puts("  ✓ #{env.filename}")

          db_vars =
            Map.take(env.variables, [
              "POSTGRES_USER",
              "POSTGRES_PASSWORD",
              "POSTGRES_DB",
              "POSTGRES_PORT"
            ])

          if map_size(db_vars) > 0 do
            Enum.each(db_vars, fn {k, v} -> IO.puts("    #{k}: #{v}") end)
          else
            IO.puts("    (no PostgreSQL variables)")
          end
        else
          IO.puts("  ✗ #{env.filename} (not found)")
        end

        IO.puts("")
      end)
    else
      IO.puts("  (no .env files found)")
    end

    IO.puts("\n⚠️  MISMATCHES & ISSUES")
    IO.puts(String.duplicate("-", 50))

    if length(results.mismatches) > 0 do
      Enum.each(results.mismatches, fn {level, msg} ->
        icon =
          case level do
            :error -> "🔴"
            :warning -> "🟡"
            :info -> "ℹ️"
          end

        IO.puts("  #{icon} [#{String.upcase("#{level}")}] #{msg}")
      end)
    else
      IO.puts("  ✓ No issues found!")
    end

    IO.puts("\n💡 RECOMMENDATIONS")
    IO.puts(String.duplicate("-", 50))

    if length(results.recommendations) > 0 do
      Enum.with_index(results.recommendations, 1)
      |> Enum.each(fn {rec, idx} ->
        IO.puts("  #{idx}. #{rec}")
      end)
    else
      IO.puts("  ✓ Setup looks good!")
    end

    IO.puts("\n" <> String.duplicate("=", 70))
    IO.puts("")
  end

  def audit_project(root) do
    config_files = [
      read_config_file(Path.join(root, "config/dev.exs")),
      read_config_file(Path.join(root, "config/test.exs")),
      read_config_file(Path.join(root, "config/runtime.exs"))
    ]

    compose_files =
      find_compose_files(root)
      |> Enum.map(&read_compose_file/1)

    env_files =
      find_env_files(root)
      |> Enum.map(&read_env_file/1)

    mismatches = identify_mismatches(config_files, compose_files, env_files)
    recommendations = generate_recommendations(mismatches, config_files, compose_files, env_files)

    %AuditResults{
      config_files: config_files,
      compose_files: compose_files,
      env_files: env_files,
      mismatches: mismatches,
      recommendations: recommendations
    }
  end

  def main(args) do
    root =
      case args do
        [path | _] -> Path.expand(path)
        _ -> File.cwd!()
      end

    if not File.exists?(root) do
      IO.puts("Error: #{root} does not exist")
      System.halt(1)
    end

    IO.puts("Auditing database setup in #{root}...\n")

    results = audit_project(root)
    print_report(results)

    # Output JSON for programmatic use
    json_output = %{
      config_files:
        Enum.map(results.config_files, fn c ->
          %{filename: c.filename, exists: c.exists, hostname: c.hostname, database: c.database}
        end),
      compose_files:
        Enum.map(results.compose_files, fn c ->
          %{
            filename: c.filename,
            exists: c.exists,
            has_postgres: c.postgres_service != nil,
            has_pgadmin: c.pgadmin_service != nil,
            postgres_image: c.postgres_image
          }
        end),
      env_files:
        Enum.map(results.env_files, fn e ->
          %{filename: e.filename, exists: e.exists}
        end),
      issues:
        Enum.map(results.mismatches, fn {level, msg} ->
          %{level: Atom.to_string(level), message: msg}
        end),
      recommendations: results.recommendations
    }

    IO.puts("\nJSON Output:")
    IO.puts(Jason.encode!(json_output, pretty: true))
  end
end

DBAuditor.main(System.argv())
