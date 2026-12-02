#lang racket

;;; Advent of Code 2025 - Day 12
;;; Solution in Racket

(require racket/string)

;;; Input parsing

(define (read-input filename)
  "Read and parse the input file"
  (file->lines filename))

;;; Part 1

(define (part1 input)
  "Solve part 1 of the puzzle"
  ;; TODO: Implement solution
  0)

;;; Part 2

(define (part2 input)
  "Solve part 2 of the puzzle"
  ;; TODO: Implement solution
  0)

;;; Main execution

(define (main)
  (define input (read-input "input"))
  (printf "Part 1: ~a~n" (part1 input))
  (printf "Part 2: ~a~n" (part2 input)))

;; Run when executed as script
(module+ main
  (main))

;; Tests (run with: raco test solution.rkt)
(module+ test
  (require rackunit)

  (define test-input
    '("test line 1"
      "test line 2"))

  (check-equal? (part1 test-input) 0 "Part 1 test")
  (check-equal? (part2 test-input) 0 "Part 2 test"))
