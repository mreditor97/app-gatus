# Home Assistant App: Gatus

## Installation

1. Navigate in your Home Assistant front-end to **Settings** -> **Apps** -> **Install app**.
2. Add the repository `https://github.com/mreditor97/homeassistant-apps` from the menu in the top right, if you
   haven't already.
3. Find the "Gatus" app and click it.
4. Click on the "INSTALL" button.

## How to use

1. Start the app.
2. Turn on **Show in sidebar** on the app page, and open **Gatus** from the sidebar.
3. On the first start the app creates an example configuration that checks Home Assistant itself. Edit it to add your
   own services (see below).
4. Check the app log output if a change doesn't show up: Gatus logs why it refused a configuration, and keeps
   running with the last one that worked.

## Configuration

App configuration:

```yaml
log_level: INFO # DEBUG, INFO, WARN, ERROR or FATAL
```

### Gatus configuration

What Gatus monitors is set in its own configuration file, `config.yaml`, in the app's configuration folder. Reach it
with the Samba share, Studio Code Server or File editor app, in the `app_configs` folder (`addon_configs` on Home
Assistant versions from before the add-on to app rename), in the folder ending in `_gatus`. Inside the app it is
`/config`.

On the first start the app writes an example `config.yaml`:

```yaml
skip-invalid-config-update: true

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

Every `*.yaml` and `*.yml` file in the folder, and in folders inside it, is read and merged, so you can split endpoints
over several files. Gatus checks for changes every 30 seconds and applies them without a restart.

Keep `skip-invalid-config-update: true` from the example. Without it, Gatus stops when it reads an invalid file, and
the app stops with it, so a typo saved mid-edit would stop all monitoring. See the [Gatus documentation][gatus-config] for every option, including endpoints,
conditions and alerting.

If your Home Assistant serves HTTPS itself (an `ssl_certificate` in its `http` configuration), change the example's
URL to `https://homeassistant:8123/manifest.json` and add `client: { insecure: true }` to it, as the certificate
won't be for the name `homeassistant`.

The example is only written when the folder has no YAML files, so your changes are never overwritten. To get it back,
remove every `*.yaml` and `*.yml` file in the folder, including in folders inside it.

Keep `storage.path` in `/data`: it is kept across restarts and app updates and included in backups. Without `storage`,
Gatus keeps its results in memory and loses them on restart.

Leave the `web` settings (`web.port`, `web.address`, `web.tls`) unset. The sidebar panel reaches Gatus over plain
HTTP on its default port, `8080`, and the log says so if Gatus doesn't answer there.

The Home Assistant `/ssl` folder is mounted read-only at `/ssl`, for example for an endpoint's client certificate.

### Secrets

Gatus replaces `${NAME}` in its configuration with environment variables, not with Home Assistant's `secrets.yaml`.
Write a literal `$` as `$$`.

## Sidebar panel

The dashboard opens from the sidebar through Home Assistant Ingress, which uses your Home Assistant login, so Gatus's
own `security` options aren't needed for it.

The badge links on an endpoint's page point to the sidebar panel's address, so they only work for someone logged in to
Home Assistant. For badges to embed elsewhere, use the status page on its own port (below).

If the panel shows that it couldn't start, the app log says why. Gatus keeps monitoring and alerting meanwhile.

## Status page on its own port

To open the status page outside Home Assistant, for example on a wall display or for a public status page, set a host
port for `8080/tcp` under **Network** on the app's **Configuration** tab. Gatus is then at `http://<home assistant>:<port>`.
That port has no Home Assistant login. If it is reachable from outside your network, turn on Gatus's `security`
options. They apply to the sidebar panel too: basic login asks for the password in the panel as well, and OIDC login
doesn't work in the panel at all.

## Support

Report problems in the [issue tracker][issue] on GitHub.

[gatus-config]: https://github.com/TwiN/gatus#configuration
[issue]: https://github.com/mreditor97/app-gatus/issues
