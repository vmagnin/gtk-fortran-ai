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
! Display an SVG file inside a GTK4 window.
!
! GtkSvg (GTK >= 4.22) is a GdkPaintable rendering SVG. It has no
! "new_from_file" constructor: the SVG file is read into a GBytes and
! parsed with gtk_svg_new_from_bytes(). The paintable is shown by a
! GtkPicture, which scales it to the window. On older GTK versions the
! fallback is gtk_picture_new_for_filename(), which renders the SVG
! through GdkPixbuf/librsvg. GtkSvg is available since GTK 4.22.
module svg_view
  use, intrinsic :: iso_c_binding, only : c_associated, c_char, c_f_pointer, c_int, &
                                          c_null_char, c_null_ptr, c_ptr, c_size_t
  use g, only : g_object_unref  !, g_bytes_new_take, g_bytes_unref
  !use gtk, only: gtk_check_version, gtk_svg_new_from_bytes, gtk_picture_new_for_paintable, &
  !               gtk_picture_new_for_filename
  implicit none
  private
  public :: svg_widget

  interface
    function c_malloc(size) bind(c, name="malloc")
      import :: c_ptr, c_size_t
      type(c_ptr)           :: c_malloc
      integer(c_size_t), value :: size
    endfunction c_malloc

     ! The following interfaces are not available in gtk-fortran 4.9 (GTK 4.20) but will be
     ! available in gtk-fortran 4.10 (with GTK 4.24):
     function g_bytes_new_take(data, size) bind(c, name="g_bytes_new_take")
       import :: c_ptr, c_size_t
       type(c_ptr)              :: g_bytes_new_take
       type(c_ptr), value       :: data
       integer(c_size_t), value :: size
     endfunction g_bytes_new_take
 
     subroutine g_bytes_unref(bytes) bind(c, name="g_bytes_unref")
       import :: c_ptr
       type(c_ptr), value :: bytes
     end subroutine g_bytes_unref
 
     function gtk_check_version(required_major, required_minor, required_micro) &
        & bind(c, name="gtk_check_version")
       import :: c_int, c_ptr
       type(c_ptr)            :: gtk_check_version
       integer(c_int), value  :: required_major, required_minor, required_micro
     endfunction gtk_check_version
 
     function gtk_svg_new_from_bytes(bytes, error) bind(c, name="gtk_svg_new_from_bytes")
       import :: c_ptr
       type(c_ptr)        :: gtk_svg_new_from_bytes
       type(c_ptr), value :: bytes
       type(c_ptr), value :: error
     endfunction gtk_svg_new_from_bytes
 
     function gtk_picture_new_for_paintable(paintable) bind(c, name="gtk_picture_new_for_paintable")
       import :: c_ptr
       type(c_ptr)        :: gtk_picture_new_for_paintable
       type(c_ptr), value :: paintable
     endfunction gtk_picture_new_for_paintable
 
     function gtk_picture_new_for_filename(filename) bind(c, name="gtk_picture_new_for_filename")
       import :: c_char, c_ptr
       type(c_ptr)                        :: gtk_picture_new_for_filename
       character(kind=c_char), intent(in) :: filename(*)
     endfunction gtk_picture_new_for_filename
  endinterface

contains
  function svg_widget(filename) result(widget)
    character(*), intent(in) :: filename
    type(c_ptr)              :: widget
    type(c_ptr)              :: paintable

    if (gtk_svg_available()) then
      paintable = svg_paintable_from_file(filename)
      widget = gtk_picture_new_for_paintable(paintable)
      call g_object_unref(paintable)
    else
      widget = gtk_picture_new_for_filename(trim(filename)//c_null_char)
    endif
  endfunction svg_widget

  logical function gtk_svg_available()
    gtk_svg_available = .not. c_associated(gtk_check_version(4_c_int, 22_c_int, 0_c_int))
  endfunction gtk_svg_available

  function svg_paintable_from_file(filename) result(paintable)
    character(*), intent(in)         :: filename
    type(c_ptr)                      :: paintable, bytes, buffer
    character(kind=c_char), pointer  :: data(:)
    integer(c_size_t)                :: buffer_size
    integer                          :: file_size, unit, stat

    open(newunit=unit, file=trim(filename), access='stream', status='old', iostat=stat)
    if (stat /= 0) error stop 'svg_view: unable to open the SVG file'
    inquire(unit=unit, size=file_size)
    if (file_size <= 0) error stop 'svg_view: empty or unreadable SVG file'

    buffer_size = int(file_size, kind=c_size_t)
    buffer = c_malloc(buffer_size)
    call c_f_pointer(buffer, data, [file_size])
    read(unit, iostat=stat) data
    close(unit)
    if (stat /= 0) error stop 'svg_view: unable to read the SVG file'

    bytes = g_bytes_new_take(buffer, buffer_size)
    paintable = gtk_svg_new_from_bytes(bytes, c_null_ptr)
    call g_bytes_unref(bytes)
    if (.not. c_associated(paintable)) error stop 'svg_view: GtkSvg failed to parse the SVG file'
  endfunction svg_paintable_from_file
endmodule svg_view
