/// Remembers how the user oriented the picture.
protocol ImageAdjustmentsStoring {
    func load() -> ImageAdjustments
    func save(_ adjustments: ImageAdjustments)
}
