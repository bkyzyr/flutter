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