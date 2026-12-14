/// Credentials were kept in a plain file before they moved to the Keychain.
func moveCredentials(from file: some ValueStorage<Credentials>, to keychain: some ValueStorage<Credentials>) {
    guard let credentials = file.load() else { return }
    keychain.save(credentials)
    if keychain.load() == credentials {
        file.delete()
    }
}
