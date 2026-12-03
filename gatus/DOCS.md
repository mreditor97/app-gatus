# Home Assistant App: Gatus

## Installation

Follow these steps to get the app installed on your system:

1. Navigate in your Home Assistant front-end to **Settings** -> **Apps**.
2. Find the "Gatus" app and click it.
3. Click on the "INSTALL" button.

## How to use

1. Start the app.
2. Turn on **Show in sidebar** on the app page, and open **Gatus** from the sidebar.
3. On the first start the app creates an example configuration that checks Home Assistant itself. Edit it to add your
   own services (see below).
4. Check the app log output if a change doesn't show up: Gatus logs why a configuration is refused.

## Configuration

App configuration:

```yaml
log_level: INFO # DEBUG, INFO, WARN, ERROR or FATAL
```

### Gatus configuration

What Gatus monitors is set in its own configuration file, `config.yaml`, in the app's configuration folder. Reach it
with the Samba share, Studio Code Server or File editor app, in `/app_configs/<repository>_gatus`. Inside the app it is
`/config`.

On the first start the app writes an example `config.yaml`:

```yaml
storage:
  type: sqlite
  path: /data/gatus.db

ui:
  title: Gatus | Home Assistant
  header: Gatus

endpoints:
  - name: Home Assistant
    group: Home Assistant
    url: http://homeassistant:8123/manifest.json
    interval: 1m
    conditions:
      - "[STATUS] == 200"
      - "[RESPONSE_TIME] < 1000"
```

Every `*.yaml` and `*.yml` file in the folder is read and merged, so you can split endpoints over several files. Gatus
picks up changes without a restart. See the [Gatus documentation][gatus-config] for every option, including endpoints,
conditions and alerting.

If your Home Assistant serves HTTPS itself (an `ssl_certificate` in its `http` configuration), change the example's
URL to `https://homeassistant:8123/manifest.json` and add `client: { insecure: true }` to it, as the certificate
won't be for the name `homeassistant`.

The example is only written when the folder has no YAML files, so your changes are never overwritten. Delete or rename
every YAML file in the folder to get it back.

Keep `storage.path` in `/data`: it is kept across restarts and app updates and included in backups. Without `storage`,
Gatus keeps its results in memory and loses them on restart.

Leave `web.port` and `web.address` unset. The sidebar panel reaches Gatus on its default port, `8080`, and the app
stops with an error if Gatus doesn't answer there.

Certificates in the Home Assistant `/ssl` folder can be read, for example for client certificates in an endpoint.

### Secrets

Gatus replaces `${NAME}` in its configuration with environment variables, not with Home Assistant's `secrets.yaml`.
Write a literal `$` as `$$`.

## Sidebar panel

The dashboard opens from the sidebar through Home Assistant Ingress, which uses your Home Assistant login. Gatus can
only serve its web interface from `/`, so the app puts nginx in front of it to serve it under the Ingress path.

Gatus's own `security` options (basic or OIDC login) aren't needed for the sidebar panel. OIDC login doesn't work in the
panel.

## Status page on its own port

To open the status page outside Home Assistant, for example on a wall display or for a public status page, set a host
port for `8080/tcp` under **Network** on the app's **Configuration** tab. Gatus is then at `http://<home assistant>:<port>`.
That port has no Home Assistant login, so use Gatus's `security` options if it is reachable from outside your network.

## Support

Got questions? [Open an issue][issue] on GitHub.

[gatus-config]: https://github.com/TwiN/gatus#configuration
[issue]: https://github.com/mreditor97/app-gatus/issues
