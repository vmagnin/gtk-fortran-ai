! MIT License
!
! Copyright (c) 2026 Vincent MAGNIN
!
! Permission is hereby granted, free of charge, to any person obtaining a copy
! of this software and associated documentation files (the "Software"), to deal
! in the Software without restriction, including without limitation the rights
! to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
! copies of the Software, and to permit persons to whom the Software is
! furnished to do so, subject to the following conditions:
!
! The above copyright notice and this permission notice shall be included in all
! copies or substantial portions of the Software.
!
! THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
! IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
! FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
! AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
! LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
! OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
! SOFTWARE.

module weierstrass_mod
  use, intrinsic :: iso_fortran_env, only: real64
  implicit none
  private
  public :: weierstrass, A_PARAM, B_PARAM

  real(real64), parameter :: A_PARAM = 0.5_real64
  real(real64), parameter :: B_PARAM = 3.0_real64
  integer, parameter :: N_TERMS = 30
  real(real64), parameter :: PI = acos(-1.0_real64)

contains

  pure function weierstrass(x) result(w)
    real(real64), intent(in) :: x
    real(real64) :: w
    real(real64) :: a_pow, b_pow
    integer :: j

    w = 0.0_real64
    a_pow = 1.0_real64
    b_pow = 1.0_real64
    do j = 0, N_TERMS
      w = w + a_pow * cos(b_pow * PI * x)
      a_pow = a_pow * A_PARAM
      b_pow = b_pow * B_PARAM
    end do
  end function weierstrass

end module weierstrass_mod
