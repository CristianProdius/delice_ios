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
}
