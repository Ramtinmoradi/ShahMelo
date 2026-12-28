# Android Release Signing

Debug builds continue to use the Android debug signing configuration.

Release builds require a private upload keystore. The repository does not contain
the keystore or its credentials.

1. Create or obtain the upload keystore and store it outside version control.
2. Copy `android/key.properties.example` to `android/key.properties`.
3. Replace every placeholder with the actual keystore values.
4. Set `storeFile` to a path relative to the Android root project. For example,
   `app/upload-keystore.jks`.
5. Keep both `key.properties` and the keystore out of Git.

The Gradle build fails early when a release task is requested without all four
signing values. It never falls back to the debug signing key.

Build an Android release bundle with:

```bash
flutter build appbundle --release
```

Keep a secure backup of the keystore and credentials. Losing the upload key can
complicate future application updates.
