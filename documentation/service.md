# elasticsearch_service

Manages the Elasticsearch systemd service unit.

## Actions

| Action       | Description                              |
|--------------|------------------------------------------|
| `:configure` | Creates systemd unit and manages service |
| `:enable`    | Enables the service                      |
| `:disable`   | Disables the service                     |
| `:start`     | Starts the service                       |
| `:stop`      | Stops the service                        |
| `:restart`   | Restarts the service                     |
| `:status`    | Checks service status                    |

## Properties

| Property          | Type                  | Default             | Description                                                                                                  |
|-------------------|-----------------------|---------------------|--------------------------------------------------------------------------------------------------------------|
| `service_name`    | String                | name property       | The systemd service unit name                                                                                |
| `instance_name`   | String                | -                   | Used to look up related elasticsearch resources                                                              |
| `service_actions` | Symbol, String, Array | `[:enable, :start]` | Actions to perform on the service                                                                            |
| `restart_policy`  | String                | `''`                | Systemd restart policy: `no`, `always`, `on-success`, `on-failure`, `on-abnormal`, `on-abort`, `on-watchdog` |
| `restart_sec`     | Integer, String       | -                   | Time to sleep before restarting (seconds or time span like `5min 20s`)                                       |

## Instance paths and limits

The service honours the configuration resource's `path_conf`, `path_bin`
and `nofile_limit`. The binary directory defaults to `bin` under `path_home`.
Systemd recreates the configured PID directory beneath `/run` or `/var/run`.
Chef manages PID paths elsewhere.

Set `process_limit` to a positive integer (default 4096). Use
`start_timeout` (default 900 seconds) and `stop_timeout` (default zero)
to control startup and shutdown. Both accept nonnegative integer seconds.
Zero disables the corresponding timeout.

## Examples

### Basic usage

```ruby
elasticsearch_service 'elasticsearch'
```

### With restart policy

```ruby
elasticsearch_service 'elasticsearch' do
  restart_policy 'on-failure'
  restart_sec 30
end
```
