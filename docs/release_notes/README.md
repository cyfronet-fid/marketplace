# Release notes for whitelabel nodes

These notes are for the operators of whitelabel nodes. Each release that
changes something for a whitelabel node has one file in this directory. The file lists the changes and the steps
that a node must do after the upgrade.

Read the notes of each version between your current version and the target
version. Start with the oldest version.

The full list of changes is in [CHANGELOG.md](../../CHANGELOG.md).

## Releases

| Version | Action required | Summary |
| --- | --- | --- |
| [5.0.1](5.0.1.md) | Only for a node with a customization directory, or with missing or damaged logos | Logos on the home page show again, SVG logos show again, logos from the backoffice forms are saved correctly, customization directory of the node is available again |
| [5.0.0](5.0.0.md) | No. Only a node that reads the log entries has steps to do. | Log entries go to a new log file by default, optional tracing with OpenTelemetry, statistics API with date ranges, a time series and unique views |
| [4.8.0](4.8.0.md) | Yes | New image name with the same method of deployment, federated search fixes, Ruby security update, optional Matomo statistics, optional Sentry, whitelabel frontend inside the image |
