
(define-map directors
  { id: uint }
  { name: (string-ascii 128), tenure-start: uint, performance-rating: uint, active: bool }
)

(define-map evaluations
  { director-id: uint, evaluation-id: uint }
  { score: uint, timestamp: uint, category: (string-ascii 32) }
)

(define-map training-records
  { director-id: uint, training-id: uint }
  { title: (string-ascii 64), completion-date: uint, duration-hours: uint }
)

(define-map board-meetings
  { meeting-id: uint }
  { date: uint, attendance-count: uint, topics-covered: (string-ascii 256), minutes-recorded: bool }
)

(define-data-var director-count uint u0)
(define-data-var evaluation-count uint u0)
(define-data-var training-count uint u0)
(define-data-var meeting-count uint u0)
(define-data-var contract-owner principal tx-sender)

(define-public (register-director (name (string-ascii 128)))
  (let
    (
      (director-id (+ (var-get director-count) u1))
    )
    (map-set directors
      { id: director-id }
      {
        name: name,
        tenure-start: u0,
        performance-rating: u0,
        active: true
      }
    )
    (var-set director-count director-id)
    (ok director-id)
  )
)

(define-public (record-evaluation (director-id uint) (score uint) (category (string-ascii 32)))
  (if (and (> score u0) (<= score u100))
    (let
      (
        (eval-id (+ (var-get evaluation-count) u1))
      )
      (map-set evaluations
        { director-id: director-id, evaluation-id: eval-id }
        {
          score: score,
          timestamp: u0,
          category: category
        }
      )
      (var-set evaluation-count eval-id)
      (ok eval-id)
    )
    (err u1)
  )
)

(define-public (record-training (director-id uint) (title (string-ascii 64)) (duration-hours uint))
  (let
    (
      (train-id (+ (var-get training-count) u1))
    )
    (map-set training-records
      { director-id: director-id, training-id: train-id }
      {
        title: title,
        completion-date: u0,
        duration-hours: duration-hours
      }
    )
    (var-set training-count train-id)
    (ok train-id)
  )
)

(define-public (schedule-board-meeting (date uint) (topics (string-ascii 256)))
  (let
    (
      (meeting-id (+ (var-get meeting-count) u1))
    )
    (map-set board-meetings
      { meeting-id: meeting-id }
      {
        date: date,
        attendance-count: u0,
        topics-covered: topics,
        minutes-recorded: false
      }
    )
    (var-set meeting-count meeting-id)
    (ok meeting-id)
  )
)

(define-read-only (get-director (id uint))
  (map-get? directors { id: id })
)

(define-read-only (get-director-count)
  (ok (var-get director-count))
)

(define-read-only (get-evaluation (director-id uint) (evaluation-id uint))
  (map-get? evaluations { director-id: director-id, evaluation-id: evaluation-id })
)

(define-read-only (get-training-record (director-id uint) (training-id uint))
  (map-get? training-records { director-id: director-id, training-id: training-id })
)

(define-read-only (get-board-meeting (meeting-id uint))
  (map-get? board-meetings { meeting-id: meeting-id })
)

