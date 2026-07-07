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

    // The backend omits question/option `id` when the source has none
    // (apps/product/src/lib/mobile/content.ts). Decoding must not fail; the id
    // falls back to the prompt/label so Identifiable stays stable.
    func testQuizDecodesWithMissingIds() throws {
        let json = #"""
        {
          "enabled": true, "title": "Check", "passingScore": 70,
          "questions": [{
            "prompt": "Cocoa origin?", "questionType": "multiple",
            "options": [
              {"label": "Africa", "isCorrect": true},
              {"label": "Asia", "isCorrect": false}
            ],
            "explanation": null
          }]
        }
        """#
        let q = try JSONDecoder().decode(LessonQuiz.self, from: Data(json.utf8))
        let question = try XCTUnwrap(q.questions.first)
        XCTAssertEqual(question.id, "Cocoa origin?")
        XCTAssertEqual(question.options.first?.id, "Africa")
        XCTAssertNil(question.explanation)
    }

    // The backend sends `category: null` for products whose category can't be
    // resolved to a slug. A non-optional String would crash decoding.
    func testProductSummaryDecodesNullCategory() throws {
        let json = #"""
        {
          "id": "p1", "name": "70% Bar", "slug": "70-bar",
          "shortDescription": "Dark", "price": 9.5, "currency": "MDL",
          "category": null, "featured": false, "availability": "in_stock",
          "imageURL": null, "weightGrams": 70
        }
        """#
        let product = try JSONDecoder().decode(ProductSummary.self, from: Data(json.utf8))
        XCTAssertNil(product.category)
        XCTAssertEqual(product.availability, .inStock)
    }

    func testTasteRecommendationsDecode() throws {
        let json = #"""
        {
          "profile": {
            "goal": "learn",
            "skillLevel": "beginner",
            "flavors": ["dark", "fruit"],
            "allergensToAvoid": ["milk"],
            "locale": "ro"
          },
          "recommendations": [{
            "kind": "course",
            "id": "course-1",
            "title": "Bean to Bar",
            "slug": "bean-to-bar",
            "description": "Temper dark chocolate.",
            "imageURL": "https://cdn/course.jpg",
            "reason": "Matches your beginner learning level.",
            "score": 46,
            "price": 199,
            "currency": null,
            "courseType": "course",
            "skillLevel": "beginner"
          }]
        }
        """#

        let response = try JSONDecoder().decode(TasteRecommendationsResponse.self, from: Data(json.utf8))
        XCTAssertEqual(response.profile.goal, .learn)
        XCTAssertEqual(response.profile.flavors, [.dark, .fruit])
        XCTAssertEqual(response.recommendations.first?.kind, .course)
        XCTAssertEqual(response.recommendations.first?.imageURL?.absoluteString, "https://cdn/course.jpg")
    }

    func testAIPromptResponseDecodesCourseContext() throws {
        let json = #"""
        {
          "context": { "kind": "course", "courseSlug": "bean-to-bar" },
          "suggestions": [{
            "id": "course-fit",
            "title": "Check the fit",
            "prompt": "Is Bean to Bar right for a beginner?"
          }]
        }
        """#

        let response = try JSONDecoder().decode(AIPromptResponse.self, from: Data(json.utf8))
        XCTAssertEqual(response.context, .course(courseSlug: "bean-to-bar"))
        XCTAssertEqual(response.suggestions.first?.prompt, "Is Bean to Bar right for a beginner?")
    }

    func testAIReplyResponseDecodesContextualSources() throws {
        let json = #"""
        {
          "context": { "kind": "course", "courseSlug": "bean-to-bar" },
          "reply": "Start Bean to Bar with a short tempering practice block.",
          "sources": [{
            "kind": "course",
            "title": "Bean to Bar",
            "slug": "bean-to-bar"
          }]
        }
        """#

        let response = try JSONDecoder().decode(AIReplyResponse.self, from: Data(json.utf8))
        XCTAssertEqual(response.context, .course(courseSlug: "bean-to-bar"))
        XCTAssertEqual(response.reply, "Start Bean to Bar with a short tempering practice block.")
        XCTAssertEqual(response.sources.first?.kind, .course)
        XCTAssertEqual(response.sources.first?.slug, "bean-to-bar")
    }
}
