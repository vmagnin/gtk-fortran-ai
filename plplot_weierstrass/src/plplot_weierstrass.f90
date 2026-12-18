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

module weierstrass_app
  use, intrinsic :: iso_c_binding, only: c_ptr, c_funptr, c_int, &
                                         c_funloc, c_null_ptr, c_null_funptr, &
                                         c_null_char, c_associated
  use gtk, only: gtk_application_window_new, gtk_window_set_title, &
                 gtk_window_set_default_size, gtk_window_set_child, &
                 gtk_drawing_area_new, gtk_drawing_area_set_content_width, &
                 gtk_drawing_area_set_content_height, &
                 gtk_drawing_area_set_draw_func, gtk_widget_show, &
                 gtk_box_new, gtk_box_append, gtk_button_new_with_label, &
                 gtk_widget_set_margin_start, gtk_widget_set_margin_end, &
                 gtk_widget_set_margin_top, gtk_widget_set_margin_bottom, &
                 g_signal_connect, GTK_ORIENTATION_HORIZONTAL, &
                 GTK_ORIENTATION_VERTICAL
  implicit none
  private
  public :: activate

  ! The most recent drawing-area size is reused for image export.
  integer(c_int), save :: plot_width = 860_c_int
  integer(c_int), save :: plot_height = 600_c_int

  ! PLplot's pl_cmd() is part of the PLplot C API.  Declaring its small
  ! interoperable interface here avoids a dependency on gtk-fortran's
  ! plplot_extra module.
  interface
    subroutine pl_cmd(command, argument) bind(c, name="pl_cmd")
      import :: c_int, c_ptr
      integer(c_int), value :: command
      type(c_ptr), value :: argument
    end subroutine pl_cmd
  end interface

contains

  ! Called by GApplication when the application is activated.
  subroutine activate(app, user_data) bind(c)
    type(c_ptr), value :: app, user_data
    type(c_ptr) :: window, drawing_area, main_box, button_box
    type(c_ptr) :: png_button, svg_button

    window = gtk_application_window_new(app)
    call gtk_window_set_title(window, &
         "Weierstrass function - gtk-fortran + PLplot"//c_null_char)
    call gtk_window_set_default_size(window, 900_c_int, 680_c_int)

    ! A vertical box contains the plot and the two export buttons.
    main_box = gtk_box_new(GTK_ORIENTATION_VERTICAL, 8_c_int)
    call gtk_widget_set_margin_start(main_box, 8_c_int)
    call gtk_widget_set_margin_end(main_box, 8_c_int)
    call gtk_widget_set_margin_top(main_box, 8_c_int)
    call gtk_widget_set_margin_bottom(main_box, 8_c_int)
    call gtk_window_set_child(window, main_box)

    drawing_area = gtk_drawing_area_new()
    call gtk_drawing_area_set_content_width(drawing_area, 860_c_int)
    call gtk_drawing_area_set_content_height(drawing_area, 600_c_int)

    ! GTK calls draw_callback whenever the drawing area needs to be redrawn.
    call gtk_drawing_area_set_draw_func(drawing_area, &
         c_funloc(draw_callback), c_null_ptr, c_null_funptr)
    call gtk_box_append(main_box, drawing_area)

    button_box = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, 8_c_int)
    call gtk_box_append(main_box, button_box)

    png_button = gtk_button_new_with_label("Save PNG"//c_null_char)
    call g_signal_connect(png_button, "clicked"//c_null_char, &
         c_funloc(save_png_clicked))
    call gtk_box_append(button_box, png_button)

    svg_button = gtk_button_new_with_label("Save SVG"//c_null_char)
    call g_signal_connect(svg_button, "clicked"//c_null_char, &
         c_funloc(save_svg_clicked))
    call gtk_box_append(button_box, svg_button)

    call gtk_widget_show(window)
  end subroutine activate


  ! GTK 4 draw function:
  !   void draw_func(GtkDrawingArea*, cairo_t*, int width, int height,
  !                  gpointer user_data)
  subroutine draw_callback(drawing_area, cairo_context, width, height, user_data) &
      bind(c)
    type(c_ptr), value :: drawing_area, cairo_context, user_data
    integer(c_int), value :: width, height

    if (.not. c_associated(cairo_context)) return
    if (width <= 0_c_int .or. height <= 0_c_int) return

    plot_width = width
    plot_height = height
    call draw_weierstrass(cairo_context, width, height)
  end subroutine draw_callback


  ! The export callbacks write files in the application's current directory.
  subroutine save_png_clicked(button, user_data) bind(c)
    type(c_ptr), value :: button, user_data
    call save_png(plot_width, plot_height)
  end subroutine save_png_clicked


  subroutine save_svg_clicked(button, user_data) bind(c)
    type(c_ptr), value :: button, user_data
    call save_svg(plot_width, plot_height)
  end subroutine save_svg_clicked


  ! Save a PNG using a Cairo image surface and the same PLplot drawing routine.
  subroutine save_png(width, height)
    use, intrinsic :: iso_c_binding, only: c_ptr, c_int, c_null_char
    use cairo, only: cairo_image_surface_create, cairo_create, cairo_destroy, &
                     cairo_surface_write_to_png, cairo_surface_destroy, &
                     cairo_surface_status
    implicit none
    integer(c_int), intent(in) :: width, height
    type(c_ptr) :: surface, cr
    integer(c_int) :: status

    ! CAIRO_FORMAT_ARGB32 is the first value (0) of cairo_format_t.
    surface = cairo_image_surface_create(0_c_int, width, height)
    if (.not. c_associated(surface)) then
      write(*,*) "Could not create the PNG image surface."
      return
    end if
    status = cairo_surface_status(surface)
    if (status /= 0_c_int) then
      call cairo_surface_destroy(surface)
      write(*,*) "Could not initialize the PNG surface (Cairo status:", status, ")"
      return
    end if

    cr = cairo_create(surface)
    if (.not. c_associated(cr)) then
      call cairo_surface_destroy(surface)
      write(*,*) "Could not create the PNG Cairo context."
      return
    end if

    call draw_weierstrass(cr, width, height)
    call cairo_destroy(cr)

    status = cairo_surface_status(surface)
    if (status == 0_c_int) then
      status = cairo_surface_write_to_png(surface, &
           "weierstrass.png"//c_null_char)
    end if

    call cairo_surface_destroy(surface)
    if (status == 0_c_int) then
      write(*,*) "Saved weierstrass.png"
    else
      write(*,*) "Error while writing weierstrass.png (Cairo status:", status, ")"
    end if
  end subroutine save_png


  ! Save an SVG using a Cairo vector surface and the same PLplot drawing routine.
  subroutine save_svg(width, height)
    use, intrinsic :: iso_c_binding, only: c_ptr, c_int, c_double, c_null_char
    use cairo, only: cairo_svg_surface_create, cairo_create, cairo_destroy, &
                     cairo_surface_finish, cairo_surface_status, &
                     cairo_surface_destroy
    implicit none
    integer(c_int), intent(in) :: width, height
    type(c_ptr) :: surface, cr
    integer(c_int) :: status

    surface = cairo_svg_surface_create("weierstrass.svg"//c_null_char, &
         real(width, c_double), real(height, c_double))
    if (.not. c_associated(surface)) then
      write(*,*) "Could not create the SVG surface."
      return
    end if
    status = cairo_surface_status(surface)
    if (status /= 0_c_int) then
      call cairo_surface_destroy(surface)
      write(*,*) "SVG output is unavailable (Cairo status:", status, ")"
      return
    end if

    cr = cairo_create(surface)
    if (.not. c_associated(cr)) then
      call cairo_surface_destroy(surface)
      write(*,*) "Could not create the SVG Cairo context."
      return
    end if

    call draw_weierstrass(cr, width, height)
    call cairo_destroy(cr)

    ! Finishing the vector surface flushes and closes the SVG document.
    call cairo_surface_finish(surface)
    status = cairo_surface_status(surface)
    call cairo_surface_destroy(surface)

    if (status == 0_c_int) then
      write(*,*) "Saved weierstrass.svg"
    else
      write(*,*) "Error while writing weierstrass.svg (Cairo status:", status, ")"
    end if
  end subroutine save_svg


  ! Draw one PLplot page into the Cairo context supplied by GTK or Cairo.
  subroutine draw_weierstrass(cairo_context, width, height)
    use, intrinsic :: iso_c_binding, only: c_ptr, c_int
    use plplot, only: PLESC_DEVINIT, plsdev, plsetopt, plscolbg, plscol0, &
                      plinit, plcol0, plenv, pllab, plline, plend
    implicit none

    type(c_ptr), intent(in) :: cairo_context
    integer(c_int), intent(in) :: width, height

    character(len=32) :: geometry
    integer :: option_status

    ! The extcairo driver needs its output dimensions explicitly.
    write(geometry, "(I0,'x',I0)") width, height

    call plsdev("extcairo")

    ! Ask extcairo to paint the plot background on each redraw.
    option_status = plsetopt("drvopt", "set_background=1")
    if (option_status /= 0) then
      write(*,*) "PLplot: unable to set the extcairo background option."
      return
    end if

    option_status = plsetopt("geometry", trim(geometry))
    if (option_status /= 0) then
      write(*,*) "PLplot: unable to set the extcairo geometry."
      return
    end if

    ! Set the plot background to white.
    call plscolbg(255, 255, 255)

    ! Start PLplot, then attach the Cairo context from GTK.
    call plinit()
    call pl_cmd(int(PLESC_DEVINIT, c_int), cairo_context)

    ! Define the two foreground colors used by this example:
    ! color index 1: black for axes, frame and labels;
    ! color index 2: dark blue for the Weierstrass curve.
    call plscol0(1, 0, 0, 0)
    call plscol0(2, 0, 0, 139)

    call plot_function()

    ! Finish this PLplot page before GTK releases its Cairo context.
    call plend()
  end subroutine draw_weierstrass


  ! Compute and plot a finite partial sum of the Weierstrass series.
  subroutine plot_function()
    use plplot, only: plflt, plcol0, plenv, pllab, plline
    implicit none

    real(plflt), parameter :: a = 0.5_plflt
    real(plflt), parameter :: b = 3.0_plflt
    real(plflt), parameter :: x_min = -3.0_plflt
    real(plflt), parameter :: x_max =  3.0_plflt
    real(plflt), parameter :: y_min = -2.1_plflt
    real(plflt), parameter :: y_max =  2.1_plflt
    real(plflt), parameter :: pi = acos(-1.0_plflt)

    ! Keep the example small and easy to modify. The omitted tail is bounded
    ! in absolute value by a**N_TERMS / (1-a) = 0.0078125.
    integer, parameter :: N_TERMS = 8
    integer, parameter :: N_SAMPLES = 120001  ! About 18 points per highest-frequency period.

    real(plflt), allocatable :: x(:), y(:)
    real(plflt) :: amplitude(N_TERMS), angular_frequency(N_TERMS)
    integer :: i, n

    allocate(x(N_SAMPLES), y(N_SAMPLES))

    ! Precompute the coefficients and frequencies of the cosine terms.
    do n = 0, N_TERMS - 1
      amplitude(n+1) = a**n
      angular_frequency(n+1) = pi * b**n
    end do

    ! Sample the interval [-3, 3] and evaluate the partial sum.
    do i = 1, N_SAMPLES
      x(i) = x_min + (x_max - x_min) * &
             real(i - 1, plflt) / real(N_SAMPLES - 1, plflt)

      y(i) = 0.0_plflt
      do n = 1, N_TERMS
        y(i) = y(i) + amplitude(n) * &
               cos(angular_frequency(n) * x(i))
      end do
    end do

    ! Draw the frame and axes in black.
    call plcol0(1)
    call plenv(x_min, x_max, y_min, y_max, 0, 1)

    ! Keep every label (axis labels and title) black.
    call plcol0(1)
    call pllab("x", "W(x)", &
         "Weierstrass function (a = 0.5, b = 3)")

    ! Draw the function in dark blue.
    call plcol0(2)
    call plline(x, y)

    deallocate(x, y)
  end subroutine plot_function

end module weierstrass_app
