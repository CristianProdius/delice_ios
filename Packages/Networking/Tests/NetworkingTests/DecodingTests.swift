import XCTest
@testable import Networking

final class DecodingTests: XCTestCase {
    func testCourseSummaryDecodes() throws {
        let json = #"""
        {
          "id": "c1", "title": "Bean to Bar", "slug": "bean-to-bar",
          "shortDescription": "Intro", "price": 199,
          "courseType": "course", "skillLevel": "beginner",
          "imageURL": "https://cdn/img.jpg",
          "chapterCount": 4, "lessonCount": 12, "duration": "6h"
        }
        """#
        let dec = JSONDecoder()
        let course = try dec.decode(CourseSummary.self, from: Data(json.utf8))
        XCTAssertEqual(course.id, "c1")
        XCTAssertEqual(course.lessonCount, 12)
        XCTAssertEqual(course.courseType, .course)
        XCTAssertEqual(course.skillLevel, .beginner)
    }

    func testQuizDecodes() throws {
        let json = #"""
        {
          "enabled": true, "title": "Check", "passingScore": 80,
          "questions": [{
            "id": "q1", "prompt": "Cocoa origin?", "questionType": "single",
            "options": [
              {"id": "a", "label": "Africa", "isCorrect": true},
              {"id": "b", "label": "Asia", "isCorrect": false}
            ],
            "explanation": "Most cocoa comes from West Africa."
          }]
        }
        """#
        let q = try JSONDecoder().decode(LessonQuiz.self, from: Data(json.utf8))
        XCTAssertEqual(q.passingScore, 80)
        XCTAssertEqual(q.questions.first?.options.count, 2)
        XCTAssertEqual(q.questions.first?.questionType, .single)
    }
}
