<!-- cSpell: ignore assetlinks -->

# Firebase Hosting

## Quick Start

https://firebase.google.com/docs/hosting/quickstart

## Deploy

```shell
cd ${ROOT_DIR} || exit 1

# add --debug to see the logs and files uploaded
firebase deploy  --only hosting
```

## Hosting entry in `firebase.json`

(includes app links associations)

```json
{
  "hosting": {
    "public": "public",
    "ignore": [
        "firebase.json", "**/.*", "**/node_modules/**"
    ],
    "headers": [
      {
        "source": "/.well-known/apple-app-site-association",
        "headers": [
          {
            "key": "Content-Type",
            "value": "application/json"
          }
        ]
      },
      {
        "source": "/.well-known/assetlinks.json",
        "headers": [
          {
            "key": "Content-Type",
            "value": "application/json"
          }
        ]
      }
    ],
    "appAssociation": "NONE",
    "rewrites": []
  }
}
```
