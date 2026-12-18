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
! A basic GTK4 video player in Fortran,
! vibe-coded with Mistral AI Vibe, 2026-12-13.
! Requirements: gtk-4-fortran, gstreamer1.0-libav

program video_player
    use, intrinsic :: iso_c_binding
    use gtk
    use g, only: g_main_loop_new, g_main_loop_run, &
                g_list_store_new, g_type_from_name, g_list_store_append
    use video_globals

    implicit none

    ! Local declarations
    type(c_ptr) :: box, button, file_filter, filter_list
    integer(8) :: file_filter_type

    ! Initialize GTK
    call gtk_init()

    ! --- Create the main window ---
    win = gtk_window_new()
    call gtk_window_set_title(win, "GTK-fortran Video Player"//c_null_char)
    call gtk_window_set_default_size(win, 1024, 768_c_int)
    call gtk_window_set_resizable(win, TRUE)

    ! --- Create a vertical box ---
    box = gtk_box_new(GTK_ORIENTATION_VERTICAL, 5_c_int)

    ! --- Create the GtkVideo widget ---
    video = gtk_video_new()
    call gtk_video_set_autoplay(video, TRUE)
    call gtk_box_append(box, video)

    ! --- Create a button to open the dialog ---
    button = gtk_button_new_with_label("Open a video..."//c_null_char)
    call gtk_box_append(box, button)

    ! --- Add the box to the window ---
    call gtk_window_set_child(win, box)

    ! --- Set up the GtkFileDialog ---
    file_dialog = gtk_file_dialog_new()
    call gtk_file_dialog_set_title(file_dialog, "Choose a video file"//c_null_char)
    call gtk_file_dialog_set_accept_label(file_dialog, "Open"//c_null_char)

    ! --- Create a filter for video files ---
    file_filter = gtk_file_filter_new()
    call gtk_file_filter_set_name(file_filter, "Video files"//c_null_char)
    call gtk_file_filter_add_pattern(file_filter, "*.mp4"//c_null_char)
    call gtk_file_filter_add_pattern(file_filter, "*.mkv"//c_null_char)
    call gtk_file_filter_add_pattern(file_filter, "*.avi"//c_null_char)
    call gtk_file_filter_add_pattern(file_filter, "*.webm"//c_null_char)

    ! --- Create a GListStore to hold the filter ---
    file_filter_type = g_type_from_name("GtkFileFilter"//c_null_char)
    filter_list = g_list_store_new(file_filter_type)
    call g_list_store_append(filter_list, file_filter)

    ! --- Assign the filters to the dialog (expects a GListModel) ---
    call gtk_file_dialog_set_filters(file_dialog, filter_list)

    ! --- Connect the "clicked" signal of the button ---
    call g_signal_connect(button, "clicked"//c_null_char, c_funloc(on_open_clicked), c_null_ptr)

    ! --- Quit the main loop when the window is closed ---
    call g_signal_connect(win, "destroy"//c_null_char, c_funloc(on_window_destroy), c_null_ptr)

    ! --- Show the window ---
    call gtk_window_present(win)


    ! Create and enter the GTK/GLib main loop:
    my_gmainloop = g_main_loop_new(c_null_ptr, FALSE)
    call g_main_loop_run(my_gmainloop)

end program video_player
