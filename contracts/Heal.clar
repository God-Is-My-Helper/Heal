;; contract-problem-solver.clar
;; Short & error-free Clarity contract for Google Clarity Web3

(define-data-var project-counter uint u0)

(define-map projects ((id uint))
  ((owner principal)
   (problem (string-ascii 60))
   (solution (string-ascii 60))
   (status (string-ascii 15))))

;; Step 1: Create a project with a problem
(define-public (create-project (problem (string-ascii 60)))
  (let ((id (var-get project-counter)))
    (begin
      (map-set projects id
        ((owner tx-sender)
         (problem problem)
         (solution "")
         (status "open")))
      (var-set project-counter (+ id u1))
      (ok id)
    )
  )
)

;; Step 2: Submit a solution
(define-public (submit-solution (id uint) (solution (string-ascii 60)))
  (match (map-get? projects id)
    project
      (begin
        (map-set projects id
          ((owner (get owner project))
           (problem (get problem project))
           (solution solution)
           (status "solved")))
        (ok "Solution submitted"))
    (err u1) ;; project not found
  )
)

;; Step 3: Obtain contract after solving
(define-public (obtain-contract (id uint))
  (match (map-get? projects id)
    project
      (if (is-eq (get status project) "solved")
          (begin
            (map-set projects id
              ((owner (get owner project))
               (problem (get problem project))
               (solution (get solution project))
               (status "contracted")))
            (ok "Contract awarded"))
          (err u2)) ;; must be solved first
    (err u3) ;; project not found
  )
)
