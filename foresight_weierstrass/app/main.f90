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
! Vibe-coded with Mistral AI Vibe.
! Plot the Weierstrass function with the foresight fpm library into an SVG file, then
! display that SVG in a GTK4 window (GtkSvg paintable inside a GtkPicture).

program weierstrass_gtk
  use, intrinsic :: iso_c_binding, only : c_funloc, c_int, c_null_char, c_null_ptr, c_ptr
  use gtk, only : g_signal_connect, gtk_application_new, G_APPLICATION_FLAGS_NONE
  use g, only : g_application_run, g_object_unref
  use weierstrass_mod, only : weierstrass_save
  use svg_view, only : svg_widget
  implicit none
  integer(c_int) :: status
  type(c_ptr)    :: app

  call weierstrass_save('weierstrass.svg')

  app = gtk_application_new("gtk-fortran.foresight.weierstrass"//c_null_char, G_APPLICATION_FLAGS_NONE)
  call g_signal_connect(app, "activate"//c_null_char, c_funloc(activate), c_null_ptr)
  status = g_application_run(app, 0_c_int, [c_null_ptr])
  call g_object_unref(app)

contains
  subroutine activate(app, gdata) bind(c)
    use, intrinsic :: iso_c_binding, only : c_ptr
    use gtk, only : gtk_application_window_new, gtk_window_set_child, &
                    gtk_window_set_default_size, gtk_window_set_title, gtk_window_present
    use svg_view, only : svg_widget
    type(c_ptr), value, intent(in) :: app, gdata
    type(c_ptr)                    :: window, child

    window = gtk_application_window_new(app)
    call gtk_window_set_default_size(window, 800, 600)
    call gtk_window_set_title(window, "Weierstrass function (a=0.5, b=3): foresight and gtk-fortran"//c_null_char)
    child = svg_widget('weierstrass.svg')
    call gtk_window_set_child(window, child)
    call gtk_window_present(window)
  endsubroutine activate
endprogram weierstrass_gtk
