;;;; "stdlib.scm", Scheme initialization code for yascm.
;; Copyright (C) 2015 Hmgle <dustgle@gmail.com>
;;
;; This program is free software: you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.
;;
;; This program is distributed in the hope that it will be useful, but
;; WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
;; General Public License for more details.
;;
;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <http://www.gnu.org/licenses/>.

(define (caar x) (car (car x)))
(define (cadr x) (car (cdr x)))
(define (cdar x) (cdr (car x)))
(define (cddr x) (cdr (cdr x)))
(define (caaar x) (car (car (car x))))
(define (caadr x) (car (car (cdr x))))
(define (cadar x) (car (cdr (car x))))
(define (caddr x) (car (cdr (cdr x))))
(define (cdaar x) (cdr (car (car x))))
(define (cdadr x) (cdr (car (cdr x))))
(define (cddar x) (cdr (cdr (car x))))
(define (cdddr x) (cdr (cdr (cdr x))))
(define (caaaar x) (car (car (car (car x)))))
(define (caaadr x) (car (car (car (cdr x)))))
(define (caadar x) (car (car (cdr (car x)))))
(define (caaddr x) (car (car (cdr (cdr x)))))
(define (cadaar x) (car (cdr (car (car x)))))
(define (cadadr x) (car (cdr (car (cdr x)))))
(define (caddar x) (car (cdr (cdr (car x)))))
(define (cadddr x) (car (cdr (cdr (cdr x)))))
(define (cdaaar x) (cdr (car (car (car x)))))
(define (cdaadr x) (cdr (car (car (cdr x)))))
(define (cdadar x) (cdr (car (cdr (car x)))))
(define (cdaddr x) (cdr (car (cdr (cdr x)))))
(define (cddaar x) (cdr (cdr (car (car x)))))
(define (cddadr x) (cdr (cdr (car (cdr x)))))
(define (cdddar x) (cdr (cdr (cdr (car x)))))
(define (cddddr x) (cdr (cdr (cdr (cdr x)))))

;; Keep single-list traversal independent of apply, which uses it too.
(define (map-one proc items)
  (if (null? items)
      '()
      (cons (proc (car items))
            (map-one proc (cdr items)))))

(define (map proc . lists)
  (define (walk rest)
    (if (memq '() rest)
        '()
        (cons (apply proc (map-one car rest))
              (walk (map-one cdr rest)))))
  (if (null? (cdr lists))
      (map-one proc (car lists))
      (walk lists)))

(define (apply proc . args)
  ;; Only the last argument is spliced. Quote each value before eval.
  (define (splice rest)
    (if (null? (cdr rest))
        (car rest)
        (cons (car rest) (splice (cdr rest)))))
  (eval (cons proc (map-one (lambda (x) (list 'quote x)) (splice args)))))

(define (not x)
  (if x #f #t))

(define (less-list? elemlist)
  (if (or (null? elemlist) (null? (cdr elemlist)))
      #t
      (if (or (> (car elemlist) (cadr elemlist))
              (= (car elemlist) (cadr elemlist)))
          #f
          (less-list? (cdr elemlist)))))

(define (< . args) (less-list? args))

(define (less-or-eq-list? elemlist)
  (if (or (null? elemlist) (null? (cdr elemlist)))
      #t
      (if (> (car elemlist) (cadr elemlist))
          #f
          (less-or-eq-list? (cdr elemlist)))))

(define (<= . args) (less-or-eq-list? args))

(define (greater-or-eq-list? elemlist)
  (if (or (null? elemlist) (null? (cdr elemlist)))
      #t
      (if (> (cadr elemlist) (car elemlist))
          #f
          (greater-or-eq-list? (cdr elemlist)))))

(define (>= . args) (greater-or-eq-list? args))

(define (zero? x) (= 0 x))
(define (positive? x) (> x 0))
(define (negative? x) (> 0 x))

(define (remainder x y)
   (- x (* y (quotient x y))))

(define (modulo x y)
   (cond ((or (and (positive? x) (negative? y))
              (and (positive? y) (negative? x)))
                  (if (zero? (remainder x y)) 0 (+ y (remainder x y))))
         (else (remainder x y))))

(define (odd? x)
   (if (zero? (remainder x 2))
       #f #t))
(define (even? x) (not (odd? x)))

(define (abs x)
   (if (> 0 x)
       (- x)
       x))

(define (fold-left proc initial items)
  (if (null? items)
      initial
      (fold-left proc (proc initial (car items)) (cdr items))))

(define (gcd . integers)
  (define (euclid a b)
    (if (zero? b)
        (abs a)
        (euclid b (remainder a b))))
  (fold-left euclid 0 integers))

(define (lcm . integers)
  (define (combine a b)
    (if (or (zero? a) (zero? b))
        0
        (abs (* (quotient a (gcd a b)) b))))
  (fold-left combine 1 integers))

(define (extremum-list compar-proc maxelem elemlist)
  (if (null? elemlist)
      maxelem
      (if (compar-proc (car elemlist) maxelem)
          (extremum-list compar-proc (car elemlist) (cdr elemlist))
          (extremum-list compar-proc maxelem (cdr elemlist)))))

(define (max head . args) (extremum-list > head args))
(define (min head . args) (extremum-list < head args))

(define (length items)
  (define (length-iter a count)
    (if (null? a)
        count
        (length-iter (cdr a) (+ 1 count))))
  (length-iter items 0))

(define (for-each proc . lists)
  (define (walk-one items)
    (if (pair? items)
        (begin
          (proc (car items))
          (walk-one (cdr items)))))
  (define (walk rest)
    (if (not (memq '() rest))
        (begin
          (apply proc (map-one car rest))
          (walk (map-one cdr rest)))))
  (if (null? (cdr lists))
      (walk-one (car lists))
      (walk lists)))

(define (write x) (display x))

(define true #t)
(define false #f)

(define (equal? a b)
  (cond ((and (pair? a) (pair? b))
         (and (equal? (car a) (car b)) 
             (equal? (cdr a) (cdr b))))
        ((and (not (pair? a)) (not (pair? b)))
         (eq? a b))
        (else false)))

(define (memq item x)
  (cond ((null? x) false)
        ((eq? item (car x)) x)
        (else (memq item (cdr x)))))

;; The eqv? is exactly the same as the eq? predicate,
;; except that it will always return #t for same primitive values.
(define eqv? eq?)
(define memv memq)

(define (member item x)
  (cond ((null? x) false)
        ((equal? item (car x)) x)
        (else (member item (cdr x)))))

(define (append . lists)
  (define (copy-prefix items tail)
    (if (null? items)
        tail
        (cons (car items) (copy-prefix (cdr items) tail))))
  (define (join rest)
    (if (null? (cdr rest))
        (car rest)
        (copy-prefix (car rest) (join (cdr rest)))))
  (if (null? lists) '() (join lists)))

(define (reverse items)
  (define (iter rest result)
    (if (null? rest)
        result
        (iter (cdr rest) (cons (car rest) result))))
  (iter items '()))

(define (list? items)
  ;; Follow the cdr chain at two speeds to detect cycles.
  (define (walk slow fast)
    (cond ((not (pair? fast)) (null? fast))
          ((not (pair? (cdr fast))) (null? (cdr fast)))
          ((eq? (cdr slow) (cddr fast)) #f)
          (else (walk (cdr slow) (cddr fast)))))
  (walk items items))

(define (list-tail items n)
  (if (= n 0)
      items
      (list-tail (cdr items) (- n 1))))

(define (list-ref items n)
  (car (list-tail items n)))

;;;; generic-assoc
(define (generic-assoc cmp obj alst)
     (cond
          ((null? alst) #f)
          ((cmp obj (caar alst)) (car alst))
          (else (generic-assoc cmp obj (cdr alst)))))

(define (assq obj alst)
     (generic-assoc eq? obj alst))
(define (assv obj alst)
     (generic-assoc eqv? obj alst))
(define (assoc obj alst)
     (generic-assoc equal? obj alst))
