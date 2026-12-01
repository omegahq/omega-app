# Assessments from the question bank

Each of the five assessment routes (`/assessment/memory`, `attention`,
`problem`, `visual`, `reasoning`) opens `AssessmentGate`
(`lib/features/assessment/presentation/bank_assessment_screen.dart`).

- It reads the active rows of the matching kind (`assessment-memory`, ...)
  through `QuestionsRepository.active`, so a row with a missing picture or the
  `needsReview` flag is never served.
- Rows are filtered by the person's age group: child up to 12, teen 13 to 17,
  adult 18 and over (the caregiver's selected person, otherwise the user). An
  unknown age means no filter. A row with no age group suits everyone.
- With at least 3 eligible rows it plays a round of 6 questions, spread over
  easy, medium and hard. With fewer, or offline, or in local mode, an
  "No questions yet" screen with a retry button opens. The built-in games
  were removed, so an empty bank means the assessment cannot run.
- The score is the share answered correctly and goes through the same
  `recordSkill` as the built-in games, so the home bars, plan and reports do
  not change.

What a bank row can express: text, four options, the answer, a picture, a
story, an exposure time and a time limit. Exposure: when a row has a picture or
story and an exposure time, they are shown for that many seconds with the
question text, then hidden and the options appear. The sheet has no separate
study text, so the question text stays visible. A time limit that runs out
counts as wrong. Hints and points are not used.

What it cannot express: the old built-in games' interactions (tapping
targets, patterns, towers, drag). Those rows would need a new row format.
