import Foundation

public enum Fixtures {
    public static let user = User(
        id: "user-1", email: "demo@delice.academy",
        name: "Maria Iancu", firstName: "Maria", lastName: "Iancu",
        image: nil, role: "student", locale: "en"
    )

    public static let tokens = AuthTokens(
        accessToken: "fixture-access",
        refreshToken: "fixture-refresh",
        expiresAt: Date().addingTimeInterval(3600)
    )

    public static let session = AuthSession(user: user, tokens: tokens)

    public static let courseSummaries: [CourseSummary] = [
        .init(id: "c1", title: "Bean to Bar Fundamentals", slug: "bean-to-bar",
              shortDescription: "Learn cocoa from harvest to tempering.",
              price: 199, courseType: .course, skillLevel: .beginner,
              imageURL: URL(string: "https://picsum.photos/seed/c1/600/400"),
              chapterCount: 4, lessonCount: 12, duration: "6h"),
        .init(id: "c2", title: "Masterclass: Ganache",
              slug: "ganache-masterclass",
              shortDescription: "Textures, ratios, infusions.",
              price: 349, courseType: .masterclass, skillLevel: .intermediate,
              imageURL: URL(string: "https://picsum.photos/seed/c2/600/400"),
              chapterCount: 3, lessonCount: 9, duration: "4h"),
        .init(id: "c3", title: "Workshop: Bonbons",
              slug: "bonbon-workshop",
              shortDescription: "Mold, fill, decorate.",
              price: 149, courseType: .workshop, skillLevel: .advanced,
              imageURL: URL(string: "https://picsum.photos/seed/c3/600/400"),
              chapterCount: 2, lessonCount: 5, duration: "2h")
    ]

    public static let chapters: [Chapter] = [
        Chapter(id: "ch1", title: "Introduction", position: 1, lessons: [
            LessonSummary(id: "l1", title: "Welcome", position: 1, duration: "5m", isPreview: true),
            LessonSummary(id: "l2", title: "Tools you'll need", position: 2, duration: "8m", isPreview: false)
        ]),
        Chapter(id: "ch2", title: "Tempering", position: 2, lessons: [
            LessonSummary(id: "l3", title: "Theory", position: 1, duration: "12m", isPreview: false),
            LessonSummary(id: "l4", title: "Hands-on", position: 2, duration: "20m", isPreview: false)
        ])
    ]

    public static func courseDetail(slug: String) -> CourseDetail {
        let summary = courseSummaries.first(where: { $0.slug == slug }) ?? courseSummaries[0]
        return CourseDetail(
            id: summary.id, title: summary.title, slug: summary.slug,
            description: "Long-form description of the course.",
            shortDescription: summary.shortDescription,
            price: summary.price, courseType: summary.courseType,
            skillLevel: summary.skillLevel, imageURL: summary.imageURL,
            galleryImageURLs: [], whatYouWillLearn: [
                "Identify cocoa origins",
                "Temper chocolate by hand",
                "Build a ganache from ratios"
            ],
            chapters: chapters, isEnrolled: true, duration: summary.duration
        )
    }

    public static let sampleQuiz = LessonQuiz(
        enabled: true, title: "Quick check", passingScore: 80,
        questions: [
            QuizQuestion(id: "q1", prompt: "Working temperature for dark chocolate?",
                         questionType: .single,
                         options: [
                            QuizOption(id: "a", label: "26–28 °C", isCorrect: false),
                            QuizOption(id: "b", label: "31–32 °C", isCorrect: true),
                            QuizOption(id: "c", label: "35–37 °C", isCorrect: false)
                         ],
                         explanation: "Dark chocolate works around 31–32 °C after tempering.")
        ]
    )

    public static func lessonDetail(id: String, courseId: String) -> LessonDetail {
        LessonDetail(
            id: id, courseId: courseId, title: "Sample lesson",
            videoURL: URL(string: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4"),
            posterURL: URL(string: "https://picsum.photos/seed/l\(id)/800/450"),
            durationSeconds: 596, description: "Demonstration video.",
            nextLessonId: nil, previousLessonId: nil, quiz: sampleQuiz
        )
    }

    public static let enrolledCourses: [EnrolledCourse] = [
        EnrolledCourse(enrollmentId: "e1", course: courseSummaries[0], progressPercent: 35,
                       completedLessons: 4, totalLessons: 12, nextLessonId: "l3"),
        EnrolledCourse(enrollmentId: "e2", course: courseSummaries[1], progressPercent: 0,
                       completedLessons: 0, totalLessons: 9, nextLessonId: "l1")
    ]

    public static let productSummaries: [ProductSummary] = [
        .init(id: "p1", name: "Dark Origin Bar 75% — Madagascar", slug: "dark-madagascar-75",
              shortDescription: "Single-origin cocoa, slow conched 72 hours.",
              price: 12, currency: "EUR", category: "bars",
              featured: true, availability: .inStock,
              imageURL: URL(string: "https://picsum.photos/seed/p1/600/600"),
              weightGrams: 70),
        .init(id: "p2", name: "Milk Hazelnut Praline Bar", slug: "milk-hazelnut-praline",
              shortDescription: "Piedmont hazelnuts, creamy 38% milk chocolate.",
              price: 10, currency: "EUR", category: "bars",
              featured: false, availability: .inStock,
              imageURL: URL(string: "https://picsum.photos/seed/p2/600/600"),
              weightGrams: 70),
        .init(id: "p3", name: "Berries & Dark — Tasting Box", slug: "berries-dark-tasting-box",
              shortDescription: "Six bonbons paired with freeze-dried Moldovan berries.",
              price: 28, currency: "EUR", category: "gift_boxes",
              featured: true, availability: .lowStock,
              imageURL: URL(string: "https://picsum.photos/seed/p3/600/600"),
              weightGrams: 180),
        .init(id: "p4", name: "Hot Chocolate Pearls", slug: "hot-chocolate-pearls",
              shortDescription: "Drop into warm milk — instant ganache.",
              price: 16, currency: "EUR", category: "drinking",
              featured: false, availability: .inStock,
              imageURL: URL(string: "https://picsum.photos/seed/p4/600/600"),
              weightGrams: 200),
        .init(id: "p5", name: "Salted Caramel Bonbons (12pc)", slug: "salted-caramel-bonbons-12",
              shortDescription: "Hand-piped caramel, fleur de sel finish.",
              price: 22, currency: "EUR", category: "bonbons",
              featured: false, availability: .outOfStock,
              imageURL: URL(string: "https://picsum.photos/seed/p5/600/600"),
              weightGrams: 120),
        .init(id: "p6", name: "Vintage Truffle Box", slug: "vintage-truffle-box",
              shortDescription: "Single-vineyard cocoa, dusted in raw cocoa.",
              price: 34, currency: "EUR", category: "gift_boxes",
              featured: true, availability: .preorder,
              imageURL: URL(string: "https://picsum.photos/seed/p6/600/600"),
              weightGrams: 200)
    ]

    public static let blogPosts: [BlogPostSummary] = [
        BlogPostSummary(
            id: "blog-1",
            title: "Single-origin Madagascar — what makes it taste like sunshine",
            slug: "single-origin-madagascar",
            excerpt: "From volcanic soil to citrus-bright fermentation: the Sambirano valley produces some of the brightest cocoa on the planet.",
            author: "Délice Editorial",
            category: .techniques,
            tags: ["origin", "madagascar"],
            featured: true,
            coverImageURL: URL(string: "https://picsum.photos/seed/blog1/1200/675"),
            publishedAt: Date().addingTimeInterval(-86400 * 5),
            updatedAt: Date().addingTimeInterval(-86400 * 5)
        ),
        BlogPostSummary(
            id: "blog-2",
            title: "Tempering by hand: a quick guide for home chocolatiers",
            slug: "tempering-by-hand",
            excerpt: "You don't need a tempering machine. Two bowls, a marble slab, and a thermometer will get you to that glossy snap.",
            author: "Délice Editorial",
            category: .techniques,
            tags: ["tempering", "beginner"],
            featured: false,
            coverImageURL: URL(string: "https://picsum.photos/seed/blog2/1200/675"),
            publishedAt: Date().addingTimeInterval(-86400 * 12),
            updatedAt: Date().addingTimeInterval(-86400 * 12)
        )
    ]

    public static func blogDetail(slug: String) -> BlogPostDetail {
        let summary = blogPosts.first(where: { $0.slug == slug }) ?? blogPosts[0]
        let body: String
        switch summary.slug {
        case "single-origin-madagascar":
            body = """
            The Sambirano valley in northwest Madagascar sits between mountains and the Indian Ocean, with mineral-rich volcanic soil that gives cocoa beans their distinctive bright, fruit-forward character. When you taste a chocolate bar that hums with red berry and citrus notes, there's a strong chance the cocoa came from here.

            Fermentation is where the magic happens. Harvested pods are cracked open, the beans are scooped into wooden boxes, and over the next five to seven days yeasts and bacteria break down the pulp and develop the precursor compounds that will become flavor. Madagascar fermentation runs hotter and faster than most origins — a signature of the region's microbiology.

            After fermentation, beans are dried on raised wooden tables for 8–10 days. Slow drying preserves the bright acidity. Rush this step and you lose the fruit notes that make Madagascar so special.

            When you next pick up a Madagascar 70%, take a moment before the first bite: warm the chocolate against your palate, breathe through your nose, and let the bright citrus and dried raspberry unfold. That's the Sambirano valley you're tasting.
            """
        case "tempering-by-hand":
            body = """
            Tempering is what gives chocolate its glossy snap and stable shelf life. The cocoa butter inside the chocolate has six possible crystal forms; only one — Form V — produces the texture and appearance you want. The whole point of tempering is to coax the cocoa butter into Form V and away from the others.

            You don't need a tempering machine to do this at home. The two-bowl seeding method is reliable and gentle, and only needs a digital probe thermometer plus a heatproof spatula.

            Start by melting 70% of your chocolate to 45°C in a bowl over warm water (the water should be no hotter than 50°C). Take it off the heat, drop in the remaining 30% — chopped fine, ideally couverture buttons — and stir slowly until everything has melted and the temperature has fallen to 31–32°C.

            Test it: dip the corner of a piece of parchment, leave it at room temperature for three minutes. If it sets glossy and snaps cleanly, you're tempered. If it sets dull or streaky, the temperature dropped too low; re-warm gently to 31–32°C and test again.

            Once you've tempered, work quickly. Pour, mold, dip, or enrobe — keep the chocolate moving at 31–32°C with a heat gun or a brief stint over the warm-water bath. With practice you'll be tempering kilo batches by feel.
            """
        default:
            body = """
            This is a sample blog post body. The real backend will replace these mock paragraphs with the published article content.

            Délice publishes weekly notes on chocolate, courses, and the craft. Stay tuned for tasting guides, technique deep-dives, and origin stories.
            """
        }

        return BlogPostDetail(
            id: summary.id,
            title: summary.title,
            slug: summary.slug,
            excerpt: summary.excerpt,
            author: summary.author,
            category: summary.category,
            tags: summary.tags,
            featured: summary.featured,
            coverImageURL: summary.coverImageURL,
            publishedAt: summary.publishedAt,
            updatedAt: summary.updatedAt,
            content: body
        )
    }

    public static func productDetail(slug: String) -> ProductDetail {
        let summary = productSummaries.first(where: { $0.slug == slug }) ?? productSummaries[0]
        return ProductDetail(
            id: summary.id, name: summary.name, slug: summary.slug,
            description: "A long-form description suited to a luxury chocolatier — origin notes, tasting profile, pairing recommendations, and craft story.",
            shortDescription: summary.shortDescription,
            price: summary.price, currency: summary.currency,
            category: summary.category, featured: summary.featured,
            availability: summary.availability, imageURL: summary.imageURL,
            galleryImageURLs: [
                URL(string: "https://picsum.photos/seed/\(summary.slug)-a/800/800"),
                URL(string: "https://picsum.photos/seed/\(summary.slug)-b/800/800")
            ].compactMap { $0 },
            weightGrams: summary.weightGrams,
            allergens: ["milk", "soy"]
        )
    }

    public static func tasteRecommendations(profile: TasteProfileRequest) -> TasteRecommendationsResponse {
        TasteRecommendationsResponse(
            profile: profile,
            recommendations: [
                TasteRecommendation(
                    kind: .course,
                    id: courseSummaries[0].id,
                    title: courseSummaries[0].title,
                    slug: courseSummaries[0].slug,
                    description: courseSummaries[0].shortDescription,
                    imageURL: courseSummaries[0].imageURL,
                    reason: "Matches your \(profile.skillLevel.rawValue) learning level and dark preferences.",
                    score: 44,
                    price: courseSummaries[0].price,
                    currency: nil,
                    courseType: courseSummaries[0].courseType,
                    skillLevel: courseSummaries[0].skillLevel
                ),
                TasteRecommendation(
                    kind: .product,
                    id: productSummaries[0].id,
                    title: productSummaries[0].name,
                    slug: productSummaries[0].slug,
                    description: productSummaries[0].shortDescription,
                    imageURL: productSummaries[0].imageURL,
                    reason: "Matches dark flavors and is ready to order.",
                    score: 12,
                    price: productSummaries[0].price,
                    currency: productSummaries[0].currency,
                    availability: productSummaries[0].availability
                )
            ]
        )
    }

    public static func aiPrompts(context: AIContext) -> AIPromptResponse {
        let suggestions: [AIPromptSuggestion]
        switch context {
        case .course(let slug):
            let title = courseSummaries.first(where: { $0.slug == slug })?.title ?? "this course"
            suggestions = [
                AIPromptSuggestion(id: "course-fit", title: "Check the fit", prompt: "Is \(title) right for a beginner?"),
                AIPromptSuggestion(id: "course-tools", title: "Prep the tools", prompt: "What tools should I prepare before starting \(title)?")
            ]
        case .product(let slug):
            let name = productSummaries.first(where: { $0.slug == slug })?.name ?? "this chocolate"
            suggestions = [
                AIPromptSuggestion(id: "product-pairing", title: "Pair it well", prompt: "What should I pair with \(name)?"),
                AIPromptSuggestion(id: "product-tasting", title: "Taste it", prompt: "How should I taste \(name) like a chocolatier?")
            ]
        case .cart(let itemSlugs):
            suggestions = [
                AIPromptSuggestion(id: "cart-gift", title: "Gift plan", prompt: "Turn this cart into a thoughtful gift: \(itemSlugs.joined(separator: ", ")).")
            ]
        case .lesson(_, let lessonId):
            suggestions = [
                AIPromptSuggestion(id: "lesson-summary", title: "Explain the lesson", prompt: "Summarize \(lessonId) into three practice steps.")
            ]
        case .dashboard, .catalog, .shop:
            suggestions = [
                AIPromptSuggestion(id: "starter", title: "Start here", prompt: "Help me choose what to practice next.")
            ]
        }
        return AIPromptResponse(context: context, suggestions: suggestions)
    }

    public static func aiReply(request: AIReplyRequest) -> AIReplyResponse {
        let reply: String
        let sources: [AIReplySource]

        switch request.context {
        case .course(let slug):
            let title = courseSummaries.first(where: { $0.slug == slug })?.title ?? "this course"
            reply = "Start \(title) with one focused tempering practice block."
            sources = [AIReplySource(kind: .course, title: title, slug: slug)]
        case .lesson(let courseSlug, let lessonId):
            reply = "Practice \(lessonId) slowly, then compare your result with the \(courseSlug) lesson goal."
            sources = [AIReplySource(kind: .lesson, title: lessonId, slug: lessonId)]
        case .product(let slug):
            let name = productSummaries.first(where: { $0.slug == slug })?.name ?? "this chocolate"
            reply = "Taste \(name) at room temperature and pair it with one contrasting flavor."
            sources = [AIReplySource(kind: .product, title: name, slug: slug)]
        case .cart:
            reply = "Confirm delivery details, allergens, and whether this cart is a tasting set or a gift."
            sources = [AIReplySource(kind: .shop, title: "Délice cart")]
        case .dashboard, .catalog:
            reply = "Choose one lesson, one practice goal, and one tasting note before adding more work."
            sources = [AIReplySource(kind: .catalog, title: "Délice course catalog")]
        case .shop:
            reply = "Pick one chocolate for contrast, one for comfort, and confirm allergens before checkout."
            sources = [AIReplySource(kind: .shop, title: "Délice shop")]
        }

        return AIReplyResponse(context: request.context, reply: reply, sources: sources)
    }
}
