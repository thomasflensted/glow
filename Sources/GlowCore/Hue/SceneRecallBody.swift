struct SceneRecallBody: Encodable {
    let recall = Recall()

    struct Recall: Encodable {
        let action = "active"
    }
}
