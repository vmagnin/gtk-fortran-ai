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

program unicode_browser
  use, intrinsic :: iso_c_binding, only: c_ptr, c_funloc, c_null_char, &
       & c_null_ptr, c_int
  use gtk, only: gtk_application_new, G_APPLICATION_FLAGS_NONE, &
       & g_signal_connect
  use g, only: g_application_run, g_object_unref
  use unicode_handlers, only: activate
  implicit none

  integer(c_int) :: status
  type(c_ptr)    :: app

  ! First, let's create a GTK application (it will initialize GTK).
  ! The application ID must contain at least one point:
  ! https://docs.gtk.org/gio/method.Application.run.html
  app = gtk_application_new("gtk-fortran.examples.unicode_browser" &
       & // c_null_char, G_APPLICATION_FLAGS_NONE)
  ! The activate signal will be sent by g_application_run().
  ! The c_funloc() function returns the C address of the callback function.
  ! The c_null_ptr means no data is transferred to the callback function.
  call g_signal_connect(app, "activate" // c_null_char, c_funloc(activate), &
       & c_null_ptr)
  ! Now, the whole application will be managed by GLib (=> main loop).
  ! Note that command line arguments argc, argv are not passed:
  status = g_application_run(app, 0_c_int, [c_null_ptr])

  print *, "You have exited the GLib main loop, bye, bye..."
  ! Memory is freed:
  call g_object_unref(app)
end program unicode_browser
