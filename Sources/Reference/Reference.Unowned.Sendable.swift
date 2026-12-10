#if !hasFeature(Embedded)
    extension Reference.Unowned {

        @frozen

        public enum Sendable {}
    }
#endif
