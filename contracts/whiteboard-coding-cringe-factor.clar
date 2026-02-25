;; whiteboard-coding-cringe-factor
;; Measures the impracticality and awkwardness of whiteboard coding interviews
;; This contract tracks whether interviewers can solve their own questions without Google
;; and calculates a "cringe factor" based on interviewer performance and question difficulty.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-already-exists (err u202))
(define-constant err-invalid-score (err u203))
(define-constant err-invalid-input (err u204))
(define-constant err-unauthorized (err u205))

;; Maximum cringe factor score (0-100 scale)
(define-constant max-cringe-score u100)

;; Cringe multiplier constants
(define-constant interviewer-failed-multiplier u3)
(define-constant no-ide-penalty u20)
(define-constant syntax-error-penalty u15)

;; Data Variables
(define-data-var session-counter uint u0)
(define-data-var total-cringe-score uint u0)
(define-data-var total-sessions uint u0)
(define-data-var failed-interviewer-count uint u0)

;; Data Maps

;; Main session storage
(define-map whiteboard-sessions
  { session-id: uint }
  {
    company-id: uint,
    interviewer: principal,
    candidate: principal,
    question-asked: (string-ascii 500),
    question-difficulty: uint,
    interviewer-solved-it: bool,
    interviewer-used-google: bool,
    interviewer-time-taken: uint,
    candidate-time-taken: uint,
    cringe-factor: uint,
    timestamp: uint,
    notes: (string-ascii 500)
  }
)

;; Interviewer performance tracking
(define-map interviewer-stats
  { interviewer: principal }
  {
    total-sessions: uint,
    questions-they-cant-solve: uint,
    google-usage-count: uint,
    average-cringe: uint,
    self-awareness-score: uint
  }
)

;; Company whiteboard culture tracking
(define-map company-whiteboard-stats
  { company-id: uint }
  {
    total-sessions: uint,
    average-cringe: uint,
    worst-cringe-session: uint,
    interviewers-who-failed: uint
  }
)

;; Question difficulty statistics
(define-map question-stats
  { question-hash: (buff 32) }
  {
    times-asked: uint,
    times-interviewer-failed: uint,
    average-difficulty: uint
  }
)

;; Read-only functions

;; Get session details
(define-read-only (get-session (session-id uint))
  (map-get? whiteboard-sessions { session-id: session-id })
)

;; Get interviewer statistics
(define-read-only (get-interviewer-stats (interviewer principal))
  (map-get? interviewer-stats { interviewer: interviewer })
)

;; Get company whiteboard statistics
(define-read-only (get-company-whiteboard-stats (company-id uint))
  (map-get? company-whiteboard-stats { company-id: company-id })
)

;; Get question statistics
(define-read-only (get-question-stats (question-hash (buff 32)))
  (map-get? question-stats { question-hash: question-hash })
)

;; Get total sessions recorded
(define-read-only (get-total-sessions)
  (ok (var-get total-sessions))
)

;; Get average cringe factor across all sessions
(define-read-only (get-average-cringe-factor)
  (let
    (
      (total (var-get total-sessions))
      (total-score (var-get total-cringe-score))
    )
    (if (> total u0)
      (ok (/ total-score total))
      (ok u0)
    )
  )
)

;; Get percentage of interviewers who failed their own questions
(define-read-only (get-interviewer-failure-rate)
  (let
    (
      (total (var-get total-sessions))
      (failed (var-get failed-interviewer-count))
    )
    (if (> total u0)
      (ok (/ (* failed u100) total))
      (ok u0)
    )
  )
)

;; Calculate cringe factor based on session parameters
(define-read-only (calculate-cringe-factor
    (question-difficulty uint)
    (interviewer-solved-it bool)
    (interviewer-used-google bool)
    (interviewer-time uint)
    (candidate-time uint)
  )
  (let
    (
      (base-cringe question-difficulty)
      (failure-bonus (if interviewer-solved-it u0 (* question-difficulty interviewer-failed-multiplier)))
      (google-penalty (if interviewer-used-google no-ide-penalty u0))
      (time-penalty (if (and interviewer-solved-it (> interviewer-time (* candidate-time u2))) syntax-error-penalty u0))
      (total-cringe (+ base-cringe failure-bonus google-penalty time-penalty))
    )
    (ok (if (> total-cringe max-cringe-score) max-cringe-score total-cringe))
  )
)

;; Public functions

;; Record a new whiteboard coding session
(define-public (record-session
    (company-id uint)
    (interviewer principal)
    (candidate principal)
    (question-asked (string-ascii 500))
    (question-difficulty uint)
    (interviewer-solved-it bool)
    (interviewer-used-google bool)
    (interviewer-time uint)
    (candidate-time uint)
    (notes (string-ascii 500))
  )
  (let
    (
      (new-session-id (+ (var-get session-counter) u1))
      (cringe-result (unwrap! (calculate-cringe-factor 
        question-difficulty 
        interviewer-solved-it 
        interviewer-used-google 
        interviewer-time 
        candidate-time
      ) err-invalid-score))
      (current-block stacks-block-height)
      (question-hash (hash160 (unwrap-panic (to-consensus-buff? question-asked))))
    )
    ;; Validate inputs
    (asserts! (<= question-difficulty max-cringe-score) err-invalid-score)
    (asserts! (> (len question-asked) u0) err-invalid-input)
    (asserts! (not (is-eq interviewer candidate)) err-invalid-input)

    ;; Store session
    (map-set whiteboard-sessions
      { session-id: new-session-id }
      {
        company-id: company-id,
        interviewer: interviewer,
        candidate: candidate,
        question-asked: question-asked,
        question-difficulty: question-difficulty,
        interviewer-solved-it: interviewer-solved-it,
        interviewer-used-google: interviewer-used-google,
        interviewer-time-taken: interviewer-time,
        candidate-time-taken: candidate-time,
        cringe-factor: cringe-result,
        timestamp: current-block,
        notes: notes
      }
    )

    ;; Update counters
    (var-set session-counter new-session-id)
    (var-set total-sessions (+ (var-get total-sessions) u1))
    (var-set total-cringe-score (+ (var-get total-cringe-score) cringe-result))

    ;; Update failed interviewer count
    (if (not interviewer-solved-it)
      (var-set failed-interviewer-count (+ (var-get failed-interviewer-count) u1))
      true
    )

    ;; Update interviewer stats
    (update-interviewer-stats interviewer cringe-result interviewer-solved-it interviewer-used-google)

    ;; Update company stats
    (update-company-whiteboard-stats company-id cringe-result interviewer-solved-it)

    ;; Update question stats
    (update-question-stats question-hash question-difficulty interviewer-solved-it)

    (ok new-session-id)
  )
)

;; Update session notes (only by session participants or owner)
(define-public (update-session-notes (session-id uint) (new-notes (string-ascii 500)))
  (let
    (
      (session (unwrap! (get-session session-id) err-not-found))
    )
    (asserts! (or 
      (is-eq tx-sender (get interviewer session))
      (is-eq tx-sender (get candidate session))
      (is-eq tx-sender contract-owner)
    ) err-unauthorized)

    (map-set whiteboard-sessions
      { session-id: session-id }
      (merge session { notes: new-notes })
    )

    (ok true)
  )
)

;; Award self-awareness points to an interviewer (owner only)
(define-public (award-self-awareness (interviewer principal) (points uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (let
      (
        (stats (default-to
          { total-sessions: u0, questions-they-cant-solve: u0, google-usage-count: u0, average-cringe: u0, self-awareness-score: u0 }
          (get-interviewer-stats interviewer)
        ))
      )
      (map-set interviewer-stats
        { interviewer: interviewer }
        (merge stats { self-awareness-score: (+ (get self-awareness-score stats) points) })
      )
    )

    (ok true)
  )
)

;; Private functions

;; Update interviewer statistics
(define-private (update-interviewer-stats 
    (interviewer principal) 
    (cringe-score uint) 
    (solved bool) 
    (used-google bool)
  )
  (let
    (
      (current-stats (default-to
        { total-sessions: u0, questions-they-cant-solve: u0, google-usage-count: u0, average-cringe: u0, self-awareness-score: u0 }
        (get-interviewer-stats interviewer)
      ))
      (new-total (+ (get total-sessions current-stats) u1))
      (new-cant-solve (if solved (get questions-they-cant-solve current-stats) (+ (get questions-they-cant-solve current-stats) u1)))
      (new-google (if used-google (+ (get google-usage-count current-stats) u1) (get google-usage-count current-stats)))
      (new-average (/ (+ (* (get average-cringe current-stats) (get total-sessions current-stats)) cringe-score) new-total))
    )
    (map-set interviewer-stats
      { interviewer: interviewer }
      {
        total-sessions: new-total,
        questions-they-cant-solve: new-cant-solve,
        google-usage-count: new-google,
        average-cringe: new-average,
        self-awareness-score: (get self-awareness-score current-stats)
      }
    )
  )
)

;; Update company whiteboard statistics
(define-private (update-company-whiteboard-stats 
    (company-id uint) 
    (cringe-score uint) 
    (interviewer-solved bool)
  )
  (let
    (
      (current-stats (default-to
        { total-sessions: u0, average-cringe: u0, worst-cringe-session: u0, interviewers-who-failed: u0 }
        (get-company-whiteboard-stats company-id)
      ))
      (new-total (+ (get total-sessions current-stats) u1))
      (new-average (/ (+ (* (get average-cringe current-stats) (get total-sessions current-stats)) cringe-score) new-total))
      (new-worst (if (> cringe-score (get worst-cringe-session current-stats)) cringe-score (get worst-cringe-session current-stats)))
      (new-failed (if interviewer-solved (get interviewers-who-failed current-stats) (+ (get interviewers-who-failed current-stats) u1)))
    )
    (map-set company-whiteboard-stats
      { company-id: company-id }
      {
        total-sessions: new-total,
        average-cringe: new-average,
        worst-cringe-session: new-worst,
        interviewers-who-failed: new-failed
      }
    )
  )
)

;; Update question statistics
(define-private (update-question-stats 
    (question-hash (buff 32)) 
    (difficulty uint) 
    (interviewer-solved bool)
  )
  (let
    (
      (current-stats (default-to
        { times-asked: u0, times-interviewer-failed: u0, average-difficulty: u0 }
        (get-question-stats question-hash)
      ))
      (new-times-asked (+ (get times-asked current-stats) u1))
      (new-failed (if interviewer-solved (get times-interviewer-failed current-stats) (+ (get times-interviewer-failed current-stats) u1)))
      (new-avg-difficulty (/ (+ (* (get average-difficulty current-stats) (get times-asked current-stats)) difficulty) new-times-asked))
    )
    (map-set question-stats
      { question-hash: question-hash }
      {
        times-asked: new-times-asked,
        times-interviewer-failed: new-failed,
        average-difficulty: new-avg-difficulty
      }
    )
  )
)

;; title: whiteboard-coding-cringe-factor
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

