# Practice 11: A Real Server

## GET /users

Status 200, Content-Type: application/json; charset=utf-8. The body is a JSON array of 10 users.

## GET /users/1

Status 200, the body is a single object.

## GET /users/999

Status 404, the body is `{}`.

## POST /users

Request body: JSON with `Content-Type: application/json`.
Status 201. The server echoes the sent fields and adds `id: 11`.

## GET /users?id=3

Status 200, the body is a list with one user, not an object.

## User

| field | JSON type | Dart type | nullable? |
| --- | --- | --- | --- |
| id | number | int | no |
| name | string | String | no |
| username | string | String | no |
| email | string | String | no |
| address | object | Address | no |
| phone | string | String | no |
| website | string | String? | yes |
| company | object | ({String name, String catchPhrase}) | no |

## Address

| field | JSON type | Dart type | nullable? |
| --- | --- | --- | --- |
| street | string | String | no |
| suite | string | String | no |
| city | string | String | no |
| zipcode | string | String | no |
| geo | object | Geo | no |

## Geo

| field | JSON type | Dart type | nullable? |
| --- | --- | --- | --- |
| lat | string | double | no |
| lng | string | double | no |

## Company

| field | JSON type | Dart type | nullable? |
| --- | --- | --- | --- |
| name | string | String | no |
| catchPhrase | string | String | no |
| bs | string | not used | no |

## Two kinds of no network

| test | result |
| --- | --- |
| Airplane mode | Offline view in ___ s |
| Wi-Fi without internet | Offline view in ___ s |

# Practice 12: Survive a Restart

## Package verdicts

- shared_preferences: publisher flutter.dev (verified), last release ___ (month, year), all six platforms, ___ pub points, ___ open issues and ___ recent commits, depends only on Flutter plugin packages, BSD-3.
- flutter_secure_storage: publisher steenbakker.dev (verified), last release ___, all six platforms, ___ pub points, ___ open issues and ___ recent commits, depends on its platform interface packages, BSD-3.
- path_provider: publisher flutter.dev (verified), last release ___, all six platforms, ___ pub points, ___ open issues and ___ recent commits, depends only on Flutter plugin packages, BSD-3.
- image_picker: publisher flutter.dev (verified), last release ___, Android, iOS, web, desktop, ___ pub points, ___ open issues and ___ recent commits, depends only on Flutter plugin packages, BSD-3.
- permission_handler: publisher baseflow.com (verified), last release ___, Android, iOS, web, Windows, ___ pub points, ___ open issues and ___ recent commits, depends on its platform packages, MIT.
- url_launcher: publisher flutter.dev (verified), last release ___, all six platforms, ___ pub points, ___ open issues and ___ recent commits, depends only on Flutter plugin packages, BSD-3.

## The caret

http: ^1.2.0 accepts every version from 1.2.0 up to, but not including, 2.0.0. It refuses 1.1.x and older, and it refuses 2.0.0 and newer, because a new major version may break the API.
Resolved in pubspec.lock: http ___.
pubspec.lock is committed for an app so every machine and every build uses the same exact versions.

pub outdated: ___ could be newer, not upgraded because ___.

## Where a token must not go

prefs.setString('token', ...) writes the token to a plain file in the app folder (an XML file or a DataStore file on Android, a plist on iOS). It can be read from a backup, with root access, or over a cable with a debug build.
Platform surprises: on iOS the Keychain item can survive an uninstall and reappear after a reinstall; on Android the Keystore key can be lost when the lock screen is removed or changed, and the saved token becomes unreadable.

## Camera permission

Android: Don't allow twice, the third tap shows no system dialog and the status is permanentlyDenied, so my own dialog opens and openAppSettings() lands on the app's permission page.
iOS: one Don't Allow is already permanentlyDenied, the system dialog is never shown again. The fourth Photos state is called limited.
# Practice 13: Where Things Go

## Why the old model could not be tested

In the old UsersModel the model built its own repository, so the first line of the test I could not write was the arrange step: there was no way to hand the model a repository that fails.

## Widget or method

A widget can be const, has its own rebuild scope, shows up by name in DevTools and can be tested alone.
A _buildHeader() method can do none of that: it rebuilds with its parent and has no name of its own.

## The planted bug

Message: type 'double' is not a subtype of type 'String' in type cast

First frame: #0 Geo.fromJson (package:users_api/features/users/user.dart:LL:CC)

Path: #1 User.fromJson ... #N UsersModel.load <asynchronous suspension>

Data that went in: user ___, field address.geo.lat, a number -37.3159 instead of the string "-37.3159".

#0 was the right place to throw, because the cast is the claim about the contract, and the wrong place to fix, because the data came from the server and fromJson must not guess; the repository maps the TypeError to BadResponseException.

# Practice 14: Ship It

## 1.0.0+1

1.0.0 is versionName: the number people see (major.minor.patch).
+1 is the build number (versionCode on Android): the number the store reads.
The build number must go up on every upload. The store refuses an upload whose number is the same or lower; the third upload with +1 is rejected.

## Key

Backup of upload-keystore.jks: ___ (not this laptop). The password is not written here.

keytool -printcert output:
```
___
```

If key.properties, the .jks and the applicationId had been committed: a classmate could sign an APK with my key and my applicationId, and Android would treat it as an update of my app on any phone that has it, or publish a look-alike under my name.
Play App Signing changes this: Google keeps the real app signing key, mine is only an upload key, and a lost or leaked upload key can be reset through Google instead of killing the app.
Two commands that scrub a file from the history (and then rotate the key anyway):
git filter-repo --invert-paths --path android/key.properties --path upload-keystore.jks
git push --force --all

## Developer host switch

fromEnvironment is read when the app is compiled, so the host is baked into the binary and cannot change at runtime; a tester who wants another host without a rebuild needs a value stored in shared_preferences.
It must never be visible in a release build, because anyone could point the app at a server of their own and capture the token and the traffic. That is why the tile and the reading of the saved host sit behind kDebugMode.

## Sizes

app-arm64-v8a-release.apk: ___ MB. debug APK: ___ MB.

## Crash log without symbols

Without the symbols folder a release crash log has only addresses like `#0 abc+0x4f2a1`, no file names.
flutter symbolize -i crash.txt -d releases/1.0.1+2/symbols/app.android-arm64.symbols