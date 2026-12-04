# Publishing arcus_flutter_server

`arcus_flutter_server` is published to [pub.dev](https://pub.dev/packages/arcus_flutter_server) under the
`testsigma.com` verified publisher. Releases are published by GitHub Actions when a version tag is pushed.
Nobody publishes from their own machine, and no secrets are stored in this repository.

## Release steps

1. **Bump the version** in `server/pubspec.yaml`:

   ```yaml
   version: 0.0.35+ts.1
   ```

2. **Add a CHANGELOG entry** at the top of `server/CHANGELOG.md`:

   ```markdown
   ## 0.0.35+ts.1

   * Fix ...
   ```

3. **Merge to `main`** through a pull request as usual.

4. **Create the tag** on `main`, using either the command line or the GitHub UI. The tag must be `v` followed
   by the exact version in `pubspec.yaml`.

   **Option A: command line**

   ```bash
   git checkout main && git pull
   git tag v0.0.35+ts.1
   git push origin v0.0.35+ts.1
   ```

   **Option B: GitHub UI (Releases)**

   1. On the repository page, open **Releases → Draft a new release**.
   2. In **Choose a tag**, type `v0.0.35+ts.1` and select **Create new tag: v0.0.35+ts.1 on publish**.
   3. Set **Target** to `main`.
   4. Set the title to `v0.0.35+ts.1`. For the notes, paste the CHANGELOG entry or click **Generate release notes**.
   5. Click **Publish release**. This creates the tag and starts the workflow.

   **Save draft** does not create the tag, so nothing is published until you click **Publish release**.

5. **Watch the run** in the repository's **Actions** tab ("Publish arcus_flutter_server to pub.dev"). If the
   `pub.dev` environment has required reviewers, approve the run when it asks. Once it finishes, the new
   version appears on pub.dev within a few minutes.

## Version numbers

Versions follow the upstream
[appium-flutter-server](https://github.com/AppiumTestDistribution/appium-flutter-server) release that our code
is based on.

| Version | Meaning |
|---|---|
| `0.0.35` | First release based on upstream 0.0.35 |
| `0.0.35+ts.1`, `0.0.35+ts.2`, … | Our fixes and features on the same upstream base |
| `0.0.36` | First release after merging upstream 0.0.36 |

Rules:

- **`+ts.N` releases must be backward compatible.** Customers on `^0.0.35` get every `0.0.35+ts.N` automatically.
  Hold breaking changes until the next upstream version bump.
- **Always use `+ts.N`, never a plain `+N`.** pub ranks a suffix starting with a letter above a numeric one, so
  mixing the two breaks version order (`0.0.35+ts.1` would count as newer than `0.0.35+5`).
- **Published versions cannot be changed or deleted.** To fix a bad release, publish the next `+ts.N`. You can
  [retract](https://dart.dev/tools/pub/publishing#retract) a version within 7 days so that new installs skip it.
- **Keep `serverVersion` in sync.** `server/lib/src/runner.dart` has `const serverVersion = '...'`, which
  `/ts/recorder/about` reports. Update it to the same version.

## What the workflow does

`.github/workflows/publish.yml` runs on tags matching `v[0-9]+.[0-9]+.[0-9]+*`:

1. Checks out the tagged commit.
2. Logs in to pub.dev with the GitHub OIDC token (`dart-lang/setup-dart`).
3. Installs Flutter (`subosito/flutter-action`).
4. Fails if the tag does not match `version:` in `server/pubspec.yaml`.
5. Runs `flutter pub get` and `flutter test` in `server/`.
6. Runs `flutter pub publish --force`.

The workflow runs from the tagged commit. A tag on a commit that does not contain `publish.yml` publishes
nothing.

## pub.dev and GitHub settings

These are already configured. They are listed here for reference, or in case they need to be set up again.

**pub.dev** (<https://pub.dev/packages/arcus_flutter_server/admin>, Automated publishing, GitHub Actions):

| Setting | Value |
|---|---|
| Enable publishing from GitHub Actions | checked |
| Repository | `TestsigmaInc/appium-flutter-server` |
| Tag pattern | `v{{version}}` |
| Enable publishing from `push` events | checked |
| Enable publishing from `workflow_dispatch` events | unchecked |
| Require GitHub Actions environment | checked, `pub.dev` |

**GitHub** (repository **Settings → Environments → `pub.dev`**):

- Deployment branches and tags: a **tag** rule `v*`, so only version tags can publish.
- Required reviewers (optional): people who must approve each release.

**Publisher:** package admins are the members of the `testsigma.com` publisher. Manage them at
<https://pub.dev/publishers/testsigma.com/admin>.

## Troubleshooting

| Symptom | Cause and fix |
|---|---|
| Workflow did not start | The tag does not match `v[0-9]+.[0-9]+.[0-9]+*`, or the tagged commit does not contain `publish.yml`. |
| `Tag vX does not match pubspec version vY` | The tag and `pubspec.yaml` disagree. Delete the tag (`git push --delete origin vX`), fix the version or the tag, and push again. |
| pub.dev rejects the upload with an authentication error | The pub.dev settings above do not match: check the repository name, the tag pattern, and the environment name `pub.dev`. |
| Job waits on "pub.dev" environment | It is waiting for a required reviewer, or the tag does not match the environment's `v*` tag rule. |
| `Version X already exists` | That version was already published. Bump to the next `+ts.N`. |
| `flutter test` fails | Fix the tests on `main`, then delete and re-push the tag, or release the next `+ts.N`. |
