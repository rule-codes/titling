public import Picture

extension Picture {
    public init(_ title: Titling.Title, at moment: Titling.Title.Moment) {
        self.init(
            title.letters(at: moment).map { letter in
                let placed = Picture.Element.group(Picture.Group([.fill(Picture.Plane.Path(letter.glyph.path), .solid(letter.color))], transform: letter.transform))
                return letter.opacity < 1 ? .layer(Picture.Layer([placed], opacity: Float(letter.opacity))) : placed
            }
        )
    }
}
