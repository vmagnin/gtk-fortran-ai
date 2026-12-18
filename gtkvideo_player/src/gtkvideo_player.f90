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
!--------------------------------------------------------------------------------

module video_globals
    use, intrinsic :: iso_c_binding
    use gtk
    use g, only: g_object_unref, g_main_loop_quit

    implicit none
    ! Widgets shared between the main program and the callbacks
    type(c_ptr) :: win, video, file_dialog
    ! The GTK/GLib main loop, so the destroy callback can stop it
    type(c_ptr) :: my_gmainloop

contains

    ! Callback for the click on the "Open a video..." button
    subroutine on_open_clicked(button, user_data) bind(c)
        type(c_ptr), value :: button, user_data

        call gtk_file_dialog_open(file_dialog, win, c_null_ptr, &
                                  c_funloc(on_file_selected), c_null_ptr)
    end subroutine on_open_clicked

    ! Callback called once the user has picked (or cancelled) a file
    subroutine on_file_selected(dialog, result, user_data) bind(c)
        type(c_ptr), value :: dialog, result, user_data
        type(c_ptr) :: gfile, error

        error = c_null_ptr

        ! Get the selected GFile (NULL if cancelled)
        gfile = gtk_file_dialog_open_finish(dialog, result, error)
        if (c_associated(gfile)) then
            call gtk_video_set_file(video, gfile)
            call g_object_unref(gfile) ! Release the reference
        end if
    end subroutine on_file_selected

    ! Callback called when the main window is closed
    subroutine on_window_destroy(widget, user_data) bind(c)
        type(c_ptr), value :: widget, user_data

        ! Stop the main loop so the program exits and gives the
        ! terminal back
        call g_main_loop_quit(my_gmainloop)
    end subroutine on_window_destroy

end module video_globals
