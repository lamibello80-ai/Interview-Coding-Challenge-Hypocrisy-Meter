;; leetcode-hard-vs-actual-job-relevance
;; Tracks the correlation between algorithmic interview questions and actual job responsibilities
;; This contract measures the hypocrisy in technical hiring by recording interview challenges
;; and comparing them to the reality of day-to-day job tasks.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-complexity (err u103))
(define-constant err-invalid-input (err u104))

;; Maximum complexity score (0-100 scale)
(define-constant max-complexity u100)

;; Default correlation coefficient (r = 0.0, representing zero correlation)
(define-constant default-correlation u0)

;; Data Variables
(define-data-var challenge-counter uint u0)
(define-data-var total-hypocrisy-score uint u0)
(define-data-var global-correlation uint u0)
(define-data-var total-challenges-recorded uint u0)

;; Data Maps

;; Main challenge storage
(define-map challenges
  { challenge-id: uint }
  {
    company-id: uint,
    interview-question: (string-ascii 500),
    question-complexity: uint,
    actual-job-task: (string-ascii 500),
    task-complexity: uint,
    hypocrisy-score: uint,
    reporter: principal,
    timestamp: uint,
    is-verified: bool
  }
)

;; Company statistics
(define-map company-stats
  { company-id: uint }
  {
    total-challenges: uint,
    average-hypocrisy: uint,
    worst-offender-score: uint
  }
)

;; Reporter contribution tracking
(define-map reporter-contributions
  { reporter: principal }
  {
    total-reports: uint,
    verified-reports: uint,
    reputation-score: uint
  }
)

;; Read-only functions

;; Get challenge details by ID
(define-read-only (get-challenge (challenge-id uint))
  (map-get? challenges { challenge-id: challenge-id })
)

;; Get company statistics
(define-read-only (get-company-stats (company-id uint))
  (map-get? company-stats { company-id: company-id })
)

;; Get reporter statistics
(define-read-only (get-reporter-stats (reporter principal))
  (map-get? reporter-contributions { reporter: reporter })
)

;; Get global correlation coefficient
(define-read-only (get-global-correlation)
  (ok (var-get global-correlation))
)

;; Get total number of challenges recorded
(define-read-only (get-total-challenges)
  (ok (var-get total-challenges-recorded))
)

;; Get current challenge counter
(define-read-only (get-challenge-counter)
  (ok (var-get challenge-counter))
)

;; Calculate hypocrisy score based on complexity difference
(define-read-only (calculate-hypocrisy-score (interview-complexity uint) (job-complexity uint))
  (begin
    (asserts! (<= interview-complexity max-complexity) err-invalid-complexity)
    (asserts! (<= job-complexity max-complexity) err-invalid-complexity)
    (if (> interview-complexity job-complexity)
      (ok (- interview-complexity job-complexity))
      (ok u0)
    )
  )
)

;; Get average hypocrisy score across all challenges
(define-read-only (get-average-hypocrisy)
  (let
    (
      (total-challenges (var-get total-challenges-recorded))
      (total-score (var-get total-hypocrisy-score))
    )
    (if (> total-challenges u0)
      (ok (/ total-score total-challenges))
      (ok u0)
    )
  )
)

;; Public functions

;; Record a new interview challenge
(define-public (record-challenge
    (company-id uint)
    (interview-question (string-ascii 500))
    (question-complexity uint)
    (actual-job-task (string-ascii 500))
    (task-complexity uint)
  )
  (let
    (
      (new-challenge-id (+ (var-get challenge-counter) u1))
      (hypocrisy-score-result (unwrap! (calculate-hypocrisy-score question-complexity task-complexity) err-invalid-complexity))
      (current-block stacks-block-height)
    )
    ;; Validate inputs
    (asserts! (<= question-complexity max-complexity) err-invalid-complexity)
    (asserts! (<= task-complexity max-complexity) err-invalid-complexity)
    (asserts! (> (len interview-question) u0) err-invalid-input)
    (asserts! (> (len actual-job-task) u0) err-invalid-input)

    ;; Store challenge
    (map-set challenges
      { challenge-id: new-challenge-id }
      {
        company-id: company-id,
        interview-question: interview-question,
        question-complexity: question-complexity,
        actual-job-task: actual-job-task,
        task-complexity: task-complexity,
        hypocrisy-score: hypocrisy-score-result,
        reporter: tx-sender,
        timestamp: current-block,
        is-verified: false
      }
    )

    ;; Update counters
    (var-set challenge-counter new-challenge-id)
    (var-set total-challenges-recorded (+ (var-get total-challenges-recorded) u1))
    (var-set total-hypocrisy-score (+ (var-get total-hypocrisy-score) hypocrisy-score-result))

    ;; Update company stats
    (update-company-stats company-id hypocrisy-score-result)

    ;; Update reporter stats
    (update-reporter-stats tx-sender)

    (ok new-challenge-id)
  )
)

;; Verify a challenge (owner only)
(define-public (verify-challenge (challenge-id uint))
  (let
    (
      (challenge (unwrap! (get-challenge challenge-id) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)

    (map-set challenges
      { challenge-id: challenge-id }
      (merge challenge { is-verified: true })
    )

    ;; Update reporter verified count
    (let
      (
        (reporter (get reporter challenge))
        (reporter-stats (default-to
          { total-reports: u0, verified-reports: u0, reputation-score: u0 }
          (get-reporter-stats reporter)
        ))
      )
      (map-set reporter-contributions
        { reporter: reporter }
        (merge reporter-stats {
          verified-reports: (+ (get verified-reports reporter-stats) u1),
          reputation-score: (+ (get reputation-score reporter-stats) u10)
        })
      )
    )

    (ok true)
  )
)

;; Update global correlation coefficient (owner only)
(define-public (update-correlation (new-correlation uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-correlation u100) err-invalid-input)
    (var-set global-correlation new-correlation)
    (ok true)
  )
)

;; Private functions

;; Update company statistics
(define-private (update-company-stats (company-id uint) (new-hypocrisy-score uint))
  (let
    (
      (current-stats (default-to
        { total-challenges: u0, average-hypocrisy: u0, worst-offender-score: u0 }
        (get-company-stats company-id)
      ))
      (new-total (+ (get total-challenges current-stats) u1))
      (new-average (/ (+ (* (get average-hypocrisy current-stats) (get total-challenges current-stats)) new-hypocrisy-score) new-total))
      (new-worst (if (> new-hypocrisy-score (get worst-offender-score current-stats))
        new-hypocrisy-score
        (get worst-offender-score current-stats)
      ))
    )
    (map-set company-stats
      { company-id: company-id }
      {
        total-challenges: new-total,
        average-hypocrisy: new-average,
        worst-offender-score: new-worst
      }
    )
  )
)

;; Update reporter contribution statistics
(define-private (update-reporter-stats (reporter principal))
  (let
    (
      (current-stats (default-to
        { total-reports: u0, verified-reports: u0, reputation-score: u0 }
        (get-reporter-stats reporter)
      ))
    )
    (map-set reporter-contributions
      { reporter: reporter }
      (merge current-stats {
        total-reports: (+ (get total-reports current-stats) u1),
        reputation-score: (+ (get reputation-score current-stats) u1)
      })
    )
  )
)

;; title: leetcode-hard-vs-actual-job-relevance
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

