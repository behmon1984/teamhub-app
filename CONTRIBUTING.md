# Contributing

## Setup

CI uses Flutter 3.44.6 (stable channel).

```bash
flutter pub get
```

## Checks

Run the same commands as CI (`.github/workflows/ci.yml`) before opening a pull
request:

```bash
bash tool/check_contract.sh
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build web --release
```

`contract/openapi.yaml` is a copy of the backend's API contract. Do not edit it
by hand. A change to the API starts in
[behmon1984/teamhub](https://github.com/behmon1984/teamhub) and is then
copied here.

## Commits and pull requests

- Use [Conventional Commits](https://www.conventionalcommits.org/), for example
  `fix(notes): keep the draft when saving fails`.
- Work on a branch and open a pull request against `main`.
- Keep each pull request to one change, and add or update tests for it.
- CI must pass before a pull request is merged.

## Contributor licence agreement

Every contribution is made under the [CLA](CLA.md). By opening a pull request you
must add this line to the pull request description:

> I have read and agree to the CLA in CLA.md

Pull requests without that line are not merged.

## Security

Do not report vulnerabilities in issues or pull requests. Follow
[SECURITY.md](SECURITY.md).
