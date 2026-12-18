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
!-------------------------------------------------------------------------------

module sierpinski
  use, intrinsic :: iso_fortran_env, only: wp => real64
  use, intrinsic :: iso_c_binding, only: c_int, c_char
  implicit none

  private
  public :: generate_sierpinski_pixels

contains

  ! Generate Sierpinski triangle pixels with color gradient using the chaos game algorithm
  subroutine generate_sierpinski_pixels(width, height, pixels, num_points)
    integer(c_int), intent(in) :: width, height, num_points
    character(kind=c_char), dimension(*), intent(out) :: pixels

    real(wp) :: xx, yy, x_new, y_new
    real(wp) :: x(1:3), y(1:3)       ! Coordinates of the 3 vertices
    real(wp) :: diag                 ! Image diagonal for distance normalization
    real(wp) :: r                    ! Random number
    integer  :: s                    ! Selected vertex number (1, 2, or 3)
    integer  :: i, p, px, py

    ! Calculate the diagonal to normalize distances (for color intensity between 0-255)
    diag = sqrt(real(width*width + height*height, kind=wp))

    ! Coordinates of the 3 vertices of an equilateral triangle
    x = [ real(width, wp)/2.0_wp,  0.0_wp,  real(width-1, wp) ]
    y = [ 0.0_wp,  real(height, wp)*sqrt(3.0_wp)/2.0_wp,  real(height, wp)*sqrt(3.0_wp)/2.0_wp ]

    ! Starting point: midpoint between vertices 1 and 2
    xx = (x(1) + x(2)) / 2.0_wp
    yy = (y(1) + y(2)) / 2.0_wp

    ! Generate points using the chaos game algorithm
    do i = 1, num_points
      call random_number(r)
      s = 1 + int(3*r)  ! Randomly select a vertex (1, 2, or 3)

      ! Compute the midpoint between the current point and the selected vertex
      xx = (xx + x(s)) / 2.0_wp
      yy = (yy + y(s)) / 2.0_wp

      ! Pixel position in the array (row-major order)
      px = nint(xx)
      py = nint(yy)

      ! Check if the point is within the image bounds
      if (px >= 1 .and. px <= width .and. py >= 1 .and. py <= height) then
        p = (py * width + px) * 3 + 1
        ! COLOR GRADIENT: each color channel is proportional to the distance
        ! from the corresponding vertex (R=vertex1, G=vertex2, B=vertex3)
        pixels(p)   = char(int(255 * sqrt((xx-x(1))**2 + (yy-y(1))**2) / diag))
        pixels(p+1) = char(int(255 * sqrt((xx-x(2))**2 + (yy-y(2))**2) / diag))
        pixels(p+2) = char(int(255 * sqrt((xx-x(3))**2 + (yy-y(3))**2) / diag))
      end if
    end do
  end subroutine generate_sierpinski_pixels
end module sierpinski

module handlers
  use, intrinsic :: iso_c_binding, only: c_ptr, c_null_ptr, c_null_funptr, c_int, &
                                       & c_double, c_char, c_null_char, c_size_t, c_loc, &
                                       & c_funloc
  use gtk, only: gtk_application_new, G_APPLICATION_FLAGS_NONE, &
               & gtk_application_window_new, gtk_widget_show, &
               & gtk_window_set_child, gtk_box_append, &
               & gtk_window_set_title, g_signal_connect, &
               & gtk_box_new, GTK_ORIENTATION_VERTICAL, FALSE, TRUE, &
               & gtk_label_new, gtk_drawing_area_new, &
               & gtk_widget_set_vexpand, gtk_widget_set_size_request, &
               & gtk_drawing_area_set_draw_func, gtk_window_set_default_size, &
               & GDK_COLORSPACE_RGB, GDK_MEMORY_R8G8B8
  use cairo, only: cairo_paint
  use gdk, only: gdk_memory_texture_new, gdk_cairo_set_source_pixbuf, gdk_pixbuf_get_from_texture
  use g, only: g_bytes_new, g_application_run, g_object_unref

  implicit none
  type(c_ptr) :: my_drawing_area, my_texture, my_pixbuf
  integer(c_int), parameter :: win_width = 800, win_height = 800
  integer(c_int), parameter :: draw_width = 800, draw_height = 800
  character(kind=c_char), dimension(:), allocatable, target :: pixel_data

contains

  subroutine draw(widget, my_cairo_context, width, height, gdata) bind(c)
    type(c_ptr), value, intent(in) :: widget, my_cairo_context, gdata
    integer(c_int), value, intent(in) :: width, height

    call gdk_cairo_set_source_pixbuf(my_cairo_context, my_pixbuf, 0d0, 0d0)
    call cairo_paint(my_cairo_context)
  end subroutine draw

  subroutine activate(app, gdata) bind(c)
    use sierpinski
    type(c_ptr), value, intent(in) :: app, gdata
    type(c_ptr) :: window, box

    window = gtk_application_window_new(app)
    call gtk_window_set_title(window, "Sierpinski Triangle with GdkTexture (gtk-fortran)"//c_null_char)
    call gtk_window_set_default_size(window, win_width, win_height)

    box = gtk_box_new(GTK_ORIENTATION_VERTICAL, 10_c_int)
    call gtk_window_set_child(window, box)

    my_drawing_area = gtk_drawing_area_new()
    call gtk_widget_set_size_request(my_drawing_area, draw_width, draw_height)
    call gtk_widget_set_vexpand(my_drawing_area, TRUE)
    call gtk_drawing_area_set_draw_func(my_drawing_area, c_funloc(draw), c_null_ptr, c_null_funptr)
    call gtk_box_append(box, my_drawing_area)

    allocate(pixel_data(draw_width * draw_height * 3))
    pixel_data = char(255)  ! Fond blanc

    call generate_sierpinski_pixels(draw_width, draw_height, pixel_data, 1000000_c_int)

    my_texture = gdk_memory_texture_new(draw_width, draw_height, GDK_MEMORY_R8G8B8, &
                     g_bytes_new(c_loc(pixel_data), int(draw_width * draw_height * 3, c_size_t)), &
                     int(draw_width * 3, c_size_t))
    my_pixbuf = gdk_pixbuf_get_from_texture(my_texture)

    call gtk_widget_show(window)
  end subroutine activate
end module handlers
