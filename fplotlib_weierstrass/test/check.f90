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

program check
  use, intrinsic :: iso_fortran_env, only: real64
  use weierstrass_mod, only: weierstrass, A_PARAM, B_PARAM
  implicit none

  real(real64) :: w
  integer :: i
  logical :: finite

  if (abs(A_PARAM - 0.5_real64) > 1.0e-12_real64 .or. abs(B_PARAM - 3.0_real64) > 1.0e-12_real64) then
    error stop "parameters must be a = 0.5 and b = 3"
  end if

  w = weierstrass(0.0_real64)
  if (abs(w - (2.0_real64 - 0.5_real64**30)) > 1.0e-12_real64) then
    error stop "W(0) should equal the geometric sum 2 - 0.5**30"
  end if

  finite = .true.
  do i = -6000, 6000
    w = weierstrass(real(i, real64) / 1000.0_real64)
    if (w /= w .or. abs(w) > 10.0_real64) then
      finite = .false.
      exit
    end if
  end do
  if (.not. finite) then
    error stop "W is not finite on [-6, 6]"
  end if

  print *, "All checks passed."

end program check
