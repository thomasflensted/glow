protocol ValueStorage<Value> {
    associatedtype Value
    func load() -> Value?
    func save(_ value: Value)
    func delete()
}
