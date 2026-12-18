! MIT License
!
! Copyright (c) 2026, Vincent MAGNIN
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
! FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.
!--------------------------------------------------------------------------------
! A small example demonstrating how to use PLplot with gtk-fortran,
! without the High Level gtk-fortran modules.
!
! The Save PNG and Save SVG buttons create weierstrass.png and
! weierstrass.svg in the current working directory.
!
! The plotted curve is a finite approximation of the Weierstrass function:
!   W(x) = sum(n=0..infinity) a**n * cos(pi * b**n * x)
! with a = 0.5 and b = 3, over x in [-3, 3].
!
! The GTK draw callback receives a Cairo context owned by GTK. The context is
! used immediately by PLplot and is never stored beyond the callback.
! Export creates its own Cairo image or SVG surface and reuses the same
! PLplot drawing routine.

program weierstrass
  use, intrinsic :: iso_c_binding, only: c_ptr, c_int, c_funloc, &
                                         c_null_char, c_null_ptr
  use gtk, only: gtk_application_new, g_signal_connect, &
                 G_APPLICATION_FLAGS_NONE
  use g, only: g_application_run, g_object_unref
  use weierstrass_app, only: activate
  implicit none

  type(c_ptr) :: app
  integer(c_int) :: status

  ! Create the GTK application. The application ID must contain a dot.
  app = gtk_application_new( &
       "gtkfortran.examples.weierstrass"//c_null_char, &
       G_APPLICATION_FLAGS_NONE)

  call g_signal_connect(app, "activate"//c_null_char, &
       c_funloc(activate), c_null_ptr)

  ! Let GLib run the application main loop.
  status = g_application_run(app, 0_c_int, [c_null_ptr])

  call g_object_unref(app)

  if (status /= 0_c_int) stop 1
end program weierstrass
