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

module handlers
  use, intrinsic :: iso_c_binding, only: c_ptr, c_int, c_char, c_size_t, &
                                         c_null_char, c_null_ptr, c_associated
  use gdk_pixbuf, only: gdk_pixbuf_loader_new, gdk_pixbuf_loader_close, &
                        gdk_pixbuf_loader_get_pixbuf, gdk_pixbuf_loader_write
  use g, only: g_object_unref
  use gtk, only: gtk_application_window_new, gtk_picture_new_for_pixbuf, &
                 gtk_window_set_default_size, gtk_window_set_title, &
                 gtk_window_set_child, gtk_widget_show
  implicit none
  private
  public :: activate, png_bytes

  character(kind=c_char), allocatable :: png_bytes(:)

contains

  subroutine activate(app, gdata) bind(c)
    type(c_ptr), value, intent(in) :: app, gdata
    type(c_ptr) :: window, picture, loader, pixbuf
    integer(c_int) :: ok

    loader = gdk_pixbuf_loader_new()
    ok = gdk_pixbuf_loader_write(loader, png_bytes, &
                                 int(size(png_bytes), c_size_t), c_null_ptr)
    ok = gdk_pixbuf_loader_close(loader, c_null_ptr)
    pixbuf = gdk_pixbuf_loader_get_pixbuf(loader)
    if (.not. c_associated(pixbuf)) then
      error stop "could not decode the rendered plot into a GdkPixbuf"
    end if

    window = gtk_application_window_new(app)
    call gtk_window_set_default_size(window, 960, 720)
    call gtk_window_set_title(window, &
        "Weierstrass function (a = 0.5, b = 3) - gtk-fortran & fplotlib"//c_null_char)
    picture = gtk_picture_new_for_pixbuf(pixbuf)
    call gtk_window_set_child(window, picture)
    call gtk_widget_show(window)
    call g_object_unref(loader)
  end subroutine activate

end module handlers
