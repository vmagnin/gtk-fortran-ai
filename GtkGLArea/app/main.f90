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
! Vibe-coded with ChatGPT.
! This example demonstrates how to use OpenGL inside a gtk-fortran application,
! using the GtkGLArea widget.

program gtk4_triangle3d
    use iso_c_binding
    use gtk
    use g
    use triangle_demo
    implicit none
    type(c_ptr) :: app
    integer(c_int) :: status

    app = gtk_application_new("org.example.gtk4.triangle3d" // c_null_char, &
                               G_APPLICATION_DEFAULT_FLAGS)
    call g_signal_connect(app, "activate" // c_null_char, &
                          c_funloc(activate), c_null_ptr)
    status = g_application_run(app, 0_c_int, [c_null_ptr])
    call g_object_unref(app)
end program gtk4_triangle3d
