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
!----------------------------------------------------------------------------------
! Weierstrass nowhere-differentiable function
!   W(x) = sum_{n=0}^{inf} a^n * cos(b^n * pi * x)
! with a=0.5, b=3, plotted by foresight into an SVG file.
module weierstrass_mod
  use foresight, only : figure_object, I4P, R8P
  implicit none
  private
  public :: weierstrass, weierstrass_save

  real(R8P), parameter :: A_EXP = 0.5_R8P
  real(R8P), parameter :: B_EXP = 3.0_R8P
  real(R8P), parameter :: PI = 4.0_R8P * atan(1.0_R8P)
  integer,   parameter :: N_TERMS = 60

contains
  pure elemental function weierstrass(x) result(w)
    real(R8P), intent(in) :: x
    real(R8P)             :: w
    integer               :: n

    w = 0.0_R8P
    do n = 0, N_TERMS
      w = w + (A_EXP**n) * cos((B_EXP**n) * PI * x)
    enddo
  endfunction weierstrass

  subroutine weierstrass_save(filename)
    character(*), intent(in) :: filename
    type(figure_object)      :: fig
    real(R8P), allocatable   :: x(:), y(:)
    integer, parameter       :: n = 2001
    integer                  :: i

    x = [(-3.0_R8P + 6.0_R8P * real(i - 1, R8P) / real(n - 1, R8P), i = 1, n)]
    y = weierstrass(x)

    call fig%init(width=800_I4P, height=600_I4P)
    call fig%set_theme('paper')
    call fig%set_font(',14')
    call fig%set_title('Weierstrass function W(x), a=0.5, b=3')
    call fig%set_xlabel('x')
    call fig%set_ylabel('W(x)')
    call fig%set_mxtics(5)
    call fig%set_mytics(5)
    call fig%set_key(.false.)
    call fig%plot(x, y, title='W(x)')
    call fig%save(filename)
  endsubroutine weierstrass_save
endmodule weierstrass_mod
