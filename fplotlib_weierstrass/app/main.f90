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

program weierstrass_plot
  use, intrinsic :: iso_c_binding, only: c_ptr, c_int, c_null_char, c_null_ptr, c_funloc, c_char
  use, intrinsic :: iso_fortran_env, only: real64
  use fplotlib, only: plot, title, xlabel, ylabel, minorticks_on, render_png
  use fplotlib_status, only: status_t
  use gtk, only: gtk_application_new, g_signal_connect, G_APPLICATION_FLAGS_NONE
  use g, only: g_application_run, g_object_unref
  use weierstrass_mod, only: weierstrass
  use handlers, only: activate, png_bytes
  implicit none

  integer, parameter :: N_POINTS = 4001
  character(len=:), allocatable :: png
  real(real64) :: x(N_POINTS), y(N_POINTS)
  real(real64) :: step, dpi
  integer :: i, n
  integer(c_int) :: status
  type(c_ptr) :: app
  type(status_t) :: st

  step = 6.0_real64 / real(N_POINTS - 1, real64)
  do i = 1, N_POINTS
    x(i) = -3.0_real64 + real(i - 1, real64) * step
    y(i) = weierstrass(x(i))
  end do

  call plot(x, y, "b-", lw=0.75_real64)
  call title("Weierstrass function: $W(x) = \sum_{n=0}^{\infty} a^n \cos(b^n \pi x)$, " &
             // "$a = 0.5$, $b = 3$")
  call xlabel("x")
  call ylabel("W(x)")
  call minorticks_on()
  dpi = 300.0_real64
  png = render_png(dpi=dpi, status=st)
  if (.not. st%ok() .or. len(png) == 0) then
    print *, "Plot rendering failed: ", trim(st%message)
    error stop 1
  end if

  n = len(png)
  allocate (png_bytes(n))
  png_bytes = transfer(png, [(achar(0, kind=c_char), i=1, n)])

  app = gtk_application_new("org.fortran.weierstrass_plot"//c_null_char, &
                            G_APPLICATION_FLAGS_NONE)
  call g_signal_connect(app, "activate"//c_null_char, c_funloc(activate), c_null_ptr)
  status = g_application_run(app, 0_c_int, [c_null_ptr])
  call g_object_unref(app)

end program weierstrass_plot
