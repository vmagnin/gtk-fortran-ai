! Sanity checks of the Weierstrass function (a=0.5, b=3), exact values:
!   W(0)   = sum a^n            = 2
!   W(2)   = W(0), period 2     = 2
!   W(1)   = sum (-a)^n         = -2
!   W(0.5) = cos(odd*pi/2)      = 0
program check_weierstrass
  use weierstrass_mod, only : weierstrass
  use foresight, only : R8P
  implicit none

  call check(0.0_R8P, 2.0_R8P,  'W(0)')
  call check(2.0_R8P, 2.0_R8P,  'W(2)')
  call check(1.0_R8P, -2.0_R8P, 'W(1)')
  call check(0.5_R8P, 0.0_R8P,  'W(0.5)')

  print '(a)', 'All checks passed.'

contains
  subroutine check(x, expected, label)
    real(R8P), intent(in)    :: x, expected
    character(*), intent(in) :: label
    real(R8P), parameter     :: tol = 1.0e-9_R8P

    if (abs(weierstrass(x) - expected) > tol) then
      print '(a,es23.15,a,es23.15)', label//' = ', weierstrass(x), ', expected ', expected
      error stop 'check_weierstrass: failed'
    endif
  endsubroutine check
endprogram check_weierstrass
