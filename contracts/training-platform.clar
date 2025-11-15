
;; title: training-platform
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

(define-map courses
  { course-id: uint }
  { title: (string-ascii 40), level: (string-ascii 20), instructor: principal, active: bool }
)

(define-map enrollments
  { enrollment-id: uint }
  { course-id: uint, student: principal, progress: uint, completed: bool }
)

(define-map certifications
  { cert-id: uint }
  { student: principal, course-id: uint, issued-at: uint, verified: bool }
)

(define-map best-practices
  { practice-id: uint }
  { topic: (string-ascii 30), description: (string-ascii 50), contributed-by: principal }
)

(define-data-var next-course-id uint u0)
(define-data-var next-enrollment-id uint u0)
(define-data-var next-cert-id uint u0)
(define-data-var next-practice-id uint u0)

;; public functions
;;

(define-public (create-course
  (title (string-ascii 40))
  (level (string-ascii 20)))
  (let ((course-id (var-get next-course-id)))
    (map-set courses
      { course-id: course-id }
      { title: title, level: level, instructor: tx-sender, active: true }
    )
    (var-set next-course-id (+ course-id u1))
    (ok course-id)
  )
)

(define-public (enroll-student
  (course-id uint))
  (let ((enrollment-id (var-get next-enrollment-id)))
    (map-set enrollments
      { enrollment-id: enrollment-id }
      { course-id: course-id, student: tx-sender, progress: u0, completed: false }
    )
    (var-set next-enrollment-id (+ enrollment-id u1))
    (ok enrollment-id)
  )
)

(define-public (update-progress
  (enrollment-id uint)
  (progress-percent uint))
  (match (map-get? enrollments { enrollment-id: enrollment-id })
    enrollment (begin
      (map-set enrollments
        { enrollment-id: enrollment-id }
        (merge enrollment { progress: progress-percent })
      )
      (ok true)
    )
    (err u404)
  )
)

(define-public (issue-certification
  (course-id uint)
  (student principal))
  (let ((cert-id (var-get next-cert-id)))
    (map-set certifications
      { cert-id: cert-id }
      { student: student, course-id: course-id, issued-at: u0, verified: true }
    )
    (var-set next-cert-id (+ cert-id u1))
    (ok cert-id)
  )
)

(define-public (contribute-best-practice
  (topic (string-ascii 30))
  (description (string-ascii 50)))
  (let ((practice-id (var-get next-practice-id)))
    (map-set best-practices
      { practice-id: practice-id }
      { topic: topic, description: description, contributed-by: tx-sender }
    )
    (var-set next-practice-id (+ practice-id u1))
    (ok practice-id)
  )
)

;; read only functions
;;

(define-read-only (get-course (course-id uint))
  (map-get? courses { course-id: course-id })
)

(define-read-only (get-enrollment (enrollment-id uint))
  (map-get? enrollments { enrollment-id: enrollment-id })
)

(define-read-only (get-certification (cert-id uint))
  (map-get? certifications { cert-id: cert-id })
)

(define-read-only (get-best-practice (practice-id uint))
  (map-get? best-practices { practice-id: practice-id })
)

;; private functions

