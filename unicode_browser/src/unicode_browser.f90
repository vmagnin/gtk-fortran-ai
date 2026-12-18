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

module unicode_handlers
  use, intrinsic :: iso_c_binding, only: c_ptr, c_loc, c_funloc, c_null_ptr, &
       & c_associated, c_f_pointer, c_int, c_int32_t, c_float, c_char, &
       & c_null_char
  ! Note: the "only" statement significantly improves the compilation time.
  use gtk, only: gtk_application_window_new, gtk_window_set_title, &
       & gtk_window_set_default_size, gtk_window_set_child, gtk_window_destroy, &
       & gtk_widget_show, gtk_widget_set_hexpand, gtk_widget_set_vexpand, &
       & gtk_widget_set_valign, GTK_ALIGN_FILL, &
       & gtk_box_new, gtk_box_append, GTK_ORIENTATION_HORIZONTAL, &
       & GTK_ORIENTATION_VERTICAL, &
       & gtk_paned_new, gtk_paned_set_start_child, gtk_paned_set_end_child, &
       & gtk_paned_set_position, &
       & gtk_scrolled_window_new, gtk_scrolled_window_set_policy, &
       & gtk_scrolled_window_set_child, GTK_POLICY_AUTOMATIC, &
       & gtk_list_view_new, gtk_list_view_set_model, &
       & gtk_column_view_new, gtk_column_view_set_model, &
       & gtk_column_view_append_column, gtk_column_view_column_new, &
       & gtk_column_view_column_set_resizable, &
       & gtk_column_view_column_set_fixed_width, &
       & gtk_signal_list_item_factory_new, gtk_list_item_set_child, &
       & gtk_list_item_get_child, gtk_list_item_get_item, &
       & gtk_tree_expander_new, gtk_tree_expander_set_child, &
       & gtk_tree_expander_get_child, gtk_tree_expander_set_list_row, &
       & gtk_tree_list_model_new, gtk_tree_list_row_get_item, &
       & gtk_single_selection_new, gtk_single_selection_set_selected, &
       & gtk_single_selection_get_selected_item, &
       & gtk_string_list_new, gtk_string_list_append, &
       & gtk_label_new, gtk_label_set_text, gtk_label_set_markup, &
       & gtk_label_set_xalign, gtk_text_new, &
       & gtk_editable_set_text, gtk_editable_get_text, &
       & FALSE, TRUE, g_signal_connect
  use g, only: g_object_unref, g_list_model_get_item, &
       & g_list_model_get_n_items, g_utf8_get_char
  use gtk_hl_container, only: hl_gtk_box_new, hl_gtk_box_pack
  use gtk_hl_button, only: hl_gtk_button_new
  implicit none

  ! The widgets that the handlers need to access:
  type(c_ptr) :: ihwin, base, pane, bottom, lbl, spacer, rbut, qbut
  type(c_ptr) :: left_scroll, left_view, right_scroll, right_view
  type(c_ptr) :: left_list, left_tree, left_sel, right_list, right_sel

  !---------------------------------------------------------------------------
  ! The Unicode blocks data.
  !---------------------------------------------------------------------------
  integer, parameter :: MAX_BLOCKS = 12
  integer, parameter :: MAX_CHARS  = 64    ! max characters per block
  integer, parameter :: MAX_REG    = 400
  integer, parameter :: NAME_LEN   = 50

  character(len=NAME_LEN, kind=c_char) :: blk_names(MAX_BLOCKS)
  integer            :: blk_cat(MAX_BLOCKS)      ! 1=alphabet 2=symbol 3=emoji
  integer(c_int32_t) :: blk_cp(MAX_BLOCKS, MAX_CHARS)
  integer            :: blk_n(MAX_BLOCKS)
  integer            :: nblk = 0

  !---------------------------------------------------------------------------
  ! The registry: each item (a GtkStringObject) is identified by an id.
  ! reg_kind: 0 = category header (left), 1 = block row (left),
  !           2 = character row (right).
  !---------------------------------------------------------------------------
  type(c_ptr)        :: reg_ptr(MAX_REG)      ! the GtkStringObject
  character(len=NAME_LEN, kind=c_char) :: reg_name(MAX_REG)
  integer            :: reg_kind(MAX_REG)
  integer            :: reg_blk(MAX_REG)      ! block index (kind 1 rows),
                                                  ! category number (headers)
  integer(c_int32_t) :: row_cp(MAX_REG)       ! code point (kind 2 rows)
  integer            :: row_nb(MAX_REG)       ! UTF-8 byte count
  type(c_ptr)        :: code_lbl(MAX_REG)     ! "Code" GtkLabel of the row
  type(c_ptr)        :: bytes_lbl(MAX_REG)    ! "Bytes" GtkLabel of the row
  logical            :: reg_used(MAX_REG)
  integer            :: n_reg = 0

  ! The column number passed as user_data to the factories
  ! (it must not be a local variable: the pointers are used later by GTK):
  integer(c_int), target :: colnum(0:2) = [0_c_int, 1_c_int, 2_c_int]

contains

  !===========================================================================
  ! Registry functions
  !===========================================================================

  !---------------------------------------------------------------------------
  ! Append a new row to the GtkStringList "list" and register it.
  ! Returns its id.
  !
  ! IMPORTANT: gtk_string_list_append() copies the string and creates its
  ! OWN GtkStringObject: the item stored in the model is not an object that
  ! we created ourselves. We therefore register the object of the model,
  ! obtained with g_list_model_get_item(). The reference it returns is
  ! deliberately kept in the registry (never unreferenced, except when the
  ! row is released), so that the pointer stays valid.
  !---------------------------------------------------------------------------
  function add_item(list, name, kind, blk, cp) result(id)
    type(c_ptr), intent(in) :: list
    character(len=*, kind=c_char), intent(in) :: name
    integer, intent(in)           :: kind, blk
    integer(c_int32_t), intent(in) :: cp
    integer :: id, i

    ! Reuse a free slot if any (the lists are rebuilt at each selection):
    id = 0
    do i = 1, n_reg
      if (.not. reg_used(i)) then
        id = i
        exit
      end if
    end do
    if (id == 0) then
      n_reg = n_reg + 1
      id = n_reg
    end if

    reg_used(id) = .true.
    reg_kind(id) = kind
    reg_blk(id)  = blk
    row_cp(id)   = cp
    row_nb(id)   = utf8_len(cp)
    code_lbl(id)  = c_null_ptr
    bytes_lbl(id) = c_null_ptr
    reg_name(id)  = name

    call gtk_string_list_append(list, trim(name) // c_null_char)
    reg_ptr(id) = g_list_model_get_item(list, &
         & g_list_model_get_n_items(list) - 1_c_int)
  end function add_item

  !---------------------------------------------------------------------------
  ! Find the id of an item from its pointer (-1 if not found).
  !---------------------------------------------------------------------------
  function item_id(item) result(id)
    type(c_ptr), value, intent(in) :: item
    integer :: id, i

    id = -1
    do i = 1, n_reg
      if (reg_used(i)) then
        if (c_associated(item, reg_ptr(i))) then
          id = i
          return
        end if
      end if
    end do
  end function item_id

  !---------------------------------------------------------------------------
  ! Release all the registered rows of the given kind: the reference kept
  ! in the registry is given back and the slot is freed.
  !---------------------------------------------------------------------------
  subroutine release_rows(kind)
    integer, intent(in) :: kind
    integer :: id

    do id = 1, n_reg
      if (reg_used(id) .and. reg_kind(id) == kind) then
        call g_object_unref(reg_ptr(id))
        reg_ptr(id)   = c_null_ptr
        reg_used(id)  = .false.
        code_lbl(id)  = c_null_ptr
        bytes_lbl(id) = c_null_ptr
      end if
    end do
  end subroutine release_rows

  !===========================================================================
  ! UTF-8 helpers
  !===========================================================================

  !---------------------------------------------------------------------------
  ! Number of UTF-8 bytes needed to encode a code point.
  !---------------------------------------------------------------------------
  function utf8_len(cp) result(nb)
    integer(c_int32_t), intent(in) :: cp
    integer :: nb

    if (cp < 128_c_int32_t) then
      nb = 1
    else if (cp < 2048_c_int32_t) then
      nb = 2
    else if (cp < 65536_c_int32_t) then
      nb = 3
    else
      nb = 4
    end if
  end function utf8_len

  !---------------------------------------------------------------------------
  ! Encode a code point into a null-terminated UTF-8 C string.
  ! (Glib offers g_unichar_to_utf8(), but the manual encoding is simple.)
  !---------------------------------------------------------------------------
  function utf8s(cp) result(s)
    integer(c_int32_t), intent(in) :: cp
    character(len=5, kind=c_char) :: s
    integer(c_int32_t) :: c

    c = cp
    if (c < 128_c_int32_t) then
      s(1:1) = achar(int(c), kind=c_char)
    else if (c < 2048_c_int32_t) then
      s(1:1) = achar(int(192_c_int32_t + c/64_c_int32_t), kind=c_char)
      s(2:2) = achar(int(128_c_int32_t + mod(c, 64_c_int32_t)), kind=c_char)
    else if (c < 65536_c_int32_t) then
      s(1:1) = achar(int(224_c_int32_t + c/4096_c_int32_t), kind=c_char)
      s(2:2) = achar(int(128_c_int32_t + mod(c/64_c_int32_t, 64_c_int32_t)), &
           & kind=c_char)
      s(3:3) = achar(int(128_c_int32_t + mod(c, 64_c_int32_t)), kind=c_char)
    else
      s(1:1) = achar(int(240_c_int32_t + c/262144_c_int32_t), kind=c_char)
      s(2:2) = achar(int(128_c_int32_t + mod(c/4096_c_int32_t, 64_c_int32_t)), &
           & kind=c_char)
      s(3:3) = achar(int(128_c_int32_t + mod(c/64_c_int32_t, 64_c_int32_t)), &
           & kind=c_char)
      s(4:4) = achar(int(128_c_int32_t + mod(c, 64_c_int32_t)), kind=c_char)
    end if
    s(utf8_len(cp)+1:5) = c_null_char
  end function utf8s

  !---------------------------------------------------------------------------
  ! Copy a C string (const gchar *) into a Fortran string, returning the
  ! number of characters found before the NUL terminator.
  !---------------------------------------------------------------------------
  subroutine cptr_to_fstr(cptr, fstr, slen)
    type(c_ptr), intent(in)       :: cptr
    character(len=*, kind=c_char), intent(out) :: fstr
    integer, intent(out)          :: slen
    character(len=1, kind=c_char), pointer :: chars(:)
    integer :: i

    fstr = ""
    slen = 0
    if (.not. c_associated(cptr)) return
    call c_f_pointer(cptr, chars, [len(fstr)])
    do i = 1, len(fstr)
      if (chars(i) == c_null_char) exit
      fstr(i:i) = chars(i)
      slen = slen + 1
    end do
  end subroutine cptr_to_fstr

  !===========================================================================
  ! The Unicode blocks (a deliberately small, non exhaustive selection).
  !===========================================================================
  subroutine init_blocks()
    integer :: lst(MAX_CHARS)
    integer :: b, cp, k

    ! -- Alphabets -----------------------------------------------------------
    b = 1   ! Latin
    k = 0
    do cp = 65, 90          ! A-Z
      k = k+1 ; lst(k) = cp
    end do
    do cp = 97, 122         ! a-z
      k = k+1 ; lst(k) = cp
    end do
    call set_block(b, 1, "Latin", lst, k)

    b = 2   ! Greek: skip U+03A2, a reserved code point
    k = 0
    do cp = 913, 969        ! U+0391-U+03C9
      if (cp /= 930) then
        k = k+1 ; lst(k) = cp
      end if
    end do
    call set_block(b, 1, "Greek", lst, k)

    b = 3   ! Cyrillic
    k = 0
    do cp = 1040, 1103      ! U+0410-U+044F
      k = k+1 ; lst(k) = cp
    end do
    call set_block(b, 1, "Cyrillic", lst, k)

    b = 4   ! Hebrew
    k = 0
    do cp = 1488, 1514      ! U+05D0-U+05EA
      k = k+1 ; lst(k) = cp
    end do
    call set_block(b, 1, "Hebrew", lst, k)

    ! -- Symbols -------------------------------------------------------------
    b = 5   ! Arrows
    lst(1:9) = [8592, 8593, 8594, 8595, &          ! U+2190-U+2193
                8656, 8657, 8658, 8659, 8660]      ! U+21D0-U+21D4
    call set_block(b, 2, "Arrows", lst, 9)

    b = 6   ! Mathematics
    lst(1:29) = [8704, 8706, 8707, 8709, 8711, 8712, 8713, 8715, &  ! U+2200..
                 8721, 8722, 8730, 8734, &                          ! U+2211..
                 8736, 8743, 8744, 8745, 8746, 8747, &              ! U+2220..
                 8776, 8800, 8801, 8804, 8805, &                    ! U+2248..
                 8834, 8835, 8838, 8839, &                          ! U+2282..
                 8853, 8855]                                        ! U+2295..
    call set_block(b, 2, "Mathematics", lst, 29)

    b = 7   ! Currency
    lst(1:11) = [36, 162, 163, 164, 165, &          ! U+0024, U+00A2-U+00A5
                 8358, 8364, 8372, 8377, 8381, 8383]
    call set_block(b, 2, "Currency", lst, 11)

    ! -- Emojis --------------------------------------------------------------
    b = 8   ! Smileys
    lst(1:10) = [128512, 128514, 128515, 128517, 128521, &
                 128525, 128532, 128557, 128578, 128634]
    call set_block(b, 3, "Smileys", lst, 10)

    b = 9   ! Travel & places
    lst(1:8) = [9992, 9875, 128640, 128652, 128663, 9981, 128506, 127757]
    ! Note: no "&" in the block names: they are displayed with
    ! gtk_label_set_markup(), which would parse it as the beginning of
    ! an XML entity (use "&amp;" or avoid the ampersand).
    call set_block(b, 3, "Travel and places", lst, 8)

    b = 10  ! Objects & symbols
    lst(1:12) = [9728, 9729, 9730, 9731, 9889, 9829, &
                 9851, 10084, 128293, 127822, 128187, 128273]
    call set_block(b, 3, "Objects and symbols", lst, 12)
  end subroutine init_blocks

  !---------------------------------------------------------------------------
  subroutine set_block(b, cat, name, lst, n)
    integer, intent(in)          :: b, cat, n
    character(len=*), intent(in) :: name
    integer, intent(in)          :: lst(:)

    blk_cat(b)  = cat
    blk_names(b) = name
    blk_n(b)    = n
    blk_cp(b, 1:n) = int(lst(1:n), c_int32_t)
    ! Count the blocks (b is passed in increasing order):
    nblk = max(nblk, b)
  end subroutine set_block

  !===========================================================================
  ! Left panel: the list of Unicode blocks
  !===========================================================================

  !---------------------------------------------------------------------------
  ! (Re)build the left GtkTreeListModel: one root row per category
  ! (Alphabets, Symbols, Emojis), foldable with its GtkTreeExpander arrow;
  ! its children are the blocks of that category, created on demand by
  ! left_create_func(). autoexpand=TRUE: the categories are initially
  ! unfolded. Then select the first block row.
  !---------------------------------------------------------------------------
  subroutine rebuild_left_list()
    character(len=NAME_LEN, kind=c_char), parameter :: &
         & cats(3) = ["Alphabets", "Symbols  ", "Emojis   "]
    integer :: c, id, pos, n, first_pos
    type(c_ptr) :: row, item

    call release_rows(0)
    call release_rows(1)

    ! The root list: the three category headers. reg_blk(id) stores the
    ! category number, used by left_create_func():
    left_list = gtk_string_list_new(c_null_ptr)
    do c = 1, 3
      id = add_item(left_list, cats(c), 0, c, 0_c_int32_t)
    end do

    ! The hierarchical model. passthrough=FALSE: the items of the model are
    ! GtkTreeListRow objects; autoexpand=TRUE: initially all unfolded:
    left_tree = gtk_tree_list_model_new(left_list, FALSE, TRUE, &
         & c_funloc(left_create_func), c_null_ptr, c_null_ptr)

    left_sel = gtk_single_selection_new(left_tree)
    call gtk_list_view_set_model(left_view, left_sel)
    call g_signal_connect(left_sel, "notify::selected-item" // c_null_char, &
         & c_funloc(left_selection_changed), c_null_ptr)

    ! Select the first block row (searching its flat position in the
    ! tree model, which contains all the rows of the expanded tree):
    first_pos = -1
    n = g_list_model_get_n_items(left_sel)
    do pos = 0, n-1
      row = g_list_model_get_item(left_sel, pos)  ! GtkTreeListRow, full ref
      item = gtk_tree_list_row_get_item(row)      ! our item, full reference
      id = item_id(item)
      call g_object_unref(item)
      call g_object_unref(row)
      if (id >= 1) then
        if (reg_kind(id) == 1) then
          first_pos = pos
          exit
        end if
      end if
    end do
    if (first_pos >= 0) then
      call gtk_single_selection_set_selected(left_sel, first_pos)
    end if
  end subroutine rebuild_left_list

  !---------------------------------------------------------------------------
  ! GtkTreeListModelCreateModelFunc: create the children model of a category
  ! header, i.e. the list of the Unicode blocks of that category.
  !---------------------------------------------------------------------------
  function left_create_func(item, gdata) bind(c) result(child)
    type(c_ptr), value, intent(in) :: item, gdata
    type(c_ptr) :: child
    integer :: id, c, b, bid

    child = c_null_ptr
    id = item_id(item)
    if (id < 1) return
    if (reg_kind(id) /= 0) return
    c = reg_blk(id)    ! the category of that header

    child = gtk_string_list_new(c_null_ptr)
    do b = 1, nblk
      if (blk_cat(b) == c) then
        bid = add_item(child, trim(blk_names(b)), 1, b, 0_c_int32_t)
      end if
    end do
  end function left_create_func

  !---------------------------------------------------------------------------
  ! GtkSignalListItemFactory "setup" signal (left panel): a GtkTreeExpander
  ! (which draws the fold/unfold arrow and indents the children) containing
  ! a simple label.
  !---------------------------------------------------------------------------
  subroutine left_setup(factory, listitem, gdata) bind(c)
    type(c_ptr), value, intent(in) :: factory, listitem, gdata
    type(c_ptr) :: widget, expander

    expander = gtk_tree_expander_new()
    widget = gtk_label_new(c_null_char)
    call gtk_label_set_xalign(widget, 0.0_c_float)
    call gtk_tree_expander_set_child(expander, widget)
    call gtk_list_item_set_child(listitem, expander)
  end subroutine left_setup

  !---------------------------------------------------------------------------
  ! GtkSignalListItemFactory "bind" signal (left panel).
  !---------------------------------------------------------------------------
  subroutine left_bind(factory, listitem, gdata) bind(c)
    type(c_ptr), value, intent(in) :: factory, listitem, gdata
    type(c_ptr) :: row, item, widget, label
    integer :: id

    row = gtk_list_item_get_item(listitem)   ! GtkTreeListRow (borrowed ref.)
    if (.not. c_associated(row)) return
    item = gtk_tree_list_row_get_item(row)   ! our GtkStringObject (full ref.)
    id = item_id(item)
    call g_object_unref(item)
    if (id < 1) return

    widget = gtk_list_item_get_child(listitem)       ! the GtkTreeExpander
    call gtk_tree_expander_set_list_row(widget, row) ! arrow and indentation
    label = gtk_tree_expander_get_child(widget)

    if (reg_kind(id) == 0) then
      ! A category header, in bold:
      call gtk_label_set_markup(label, "<b>" // trim(reg_name(id)) &
           & // "</b>" // c_null_char)
    else
      call gtk_label_set_markup(label, trim(reg_name(id)) // c_null_char)
    end if
  end subroutine left_bind

  !---------------------------------------------------------------------------
  ! "notify::selected-item" signal of the GtkSingleSelection of the left
  ! panel: load the characters of the newly selected block.
  !
  ! We deliberately use that signal instead of "selection-changed": the
  ! position argument of the latter describes the range that changed, which
  ! is not always the currently selected row (rows are added or removed
  ! when a category is folded or unfolded). We therefore read the current
  ! selection directly from the selection model.
  !---------------------------------------------------------------------------
  subroutine left_selection_changed(obj, pspec, gdata) bind(c)
    type(c_ptr), value, intent(in) :: obj, pspec, gdata
    type(c_ptr) :: row, item
    integer :: id

    ! The selected item of the GtkSingleSelection is a GtkTreeListRow
    ! (the left tree model is used with passthrough=FALSE):
    row = gtk_single_selection_get_selected_item(left_sel)  ! borrowed ref.
    if (.not. c_associated(row)) return
    item = gtk_tree_list_row_get_item(row)   ! our GtkStringObject (full ref.)
    id = item_id(item)
    call g_object_unref(item)
    if (id < 1) return

    if (reg_kind(id) == 1) then
      call load_block(reg_blk(id))
    end if
    ! Selecting a category header (reg_kind == 0) is simply ignored.
  end subroutine left_selection_changed

  !===========================================================================
  ! Right panel: the GtkColumnView with the characters of a block
  !===========================================================================

  !---------------------------------------------------------------------------
  ! (Re)build the right GtkStringList with the characters of block b.
  ! The item string is the character itself (encoded in UTF-8), but the
  ! data really displayed are the parallel Fortran arrays.
  !---------------------------------------------------------------------------
  subroutine load_block(b)
    integer, intent(in) :: b
    integer :: i, id

    print "('Characters of block: ', A)", trim(blk_names(b))

    call release_rows(2)

    right_list = gtk_string_list_new(c_null_ptr)
    do i = 1, blk_n(b)
      id = add_item(right_list, utf8s(blk_cp(b, i)), 2, b, blk_cp(b, i))
    end do

    right_sel = gtk_single_selection_new(right_list)
    call gtk_column_view_set_model(right_view, right_sel)
  end subroutine load_block

  !---------------------------------------------------------------------------
  ! GtkSignalListItemFactory "setup" signal (right panel).
  ! gdata points to the column number.
  !---------------------------------------------------------------------------
  subroutine right_setup(factory, listitem, gdata) bind(c)
    type(c_ptr), value, intent(in) :: factory, listitem, gdata
    integer(c_int), pointer :: colp
    type(c_ptr) :: widget

    call c_f_pointer(gdata, colp)

    if (colp == 0_c_int) then
      ! "Character" column: an editable GtkText:
      widget = gtk_text_new()
      call gtk_list_item_set_child(listitem, widget)
      ! Connect once per widget (widgets are recycled between rows):
      call g_signal_connect(widget, "changed" // c_null_char, &
           & c_funloc(char_changed), listitem)
    else
      ! "Code" and "Bytes" columns: simple labels:
      widget = gtk_label_new(c_null_char)
      call gtk_label_set_xalign(widget, 0.0_c_float)
      call gtk_list_item_set_child(listitem, widget)
    end if
  end subroutine right_setup

  !---------------------------------------------------------------------------
  ! GtkSignalListItemFactory "bind" signal (right panel).
  !---------------------------------------------------------------------------
  subroutine right_bind(factory, listitem, gdata) bind(c)
    type(c_ptr), value, intent(in) :: factory, listitem, gdata
    integer(c_int), pointer :: colp
    type(c_ptr) :: item, widget
    integer :: col, id
    character(len=16) :: buf

    call c_f_pointer(gdata, colp)
    col = colp

    item = gtk_list_item_get_item(listitem)   ! borrowed reference: no unref
    if (.not. c_associated(item)) return
    id = item_id(item)
    if (id < 1) return
    widget = gtk_list_item_get_child(listitem)

    select case (col)
    case (0)
      ! Setting the text emits the "changed" signal, but the handler sees
      ! that the code point does not change and returns immediately.
      call gtk_editable_set_text(widget, utf8s(row_cp(id)))
    case (1)
      if (row_cp(id) < 65536_c_int32_t) then
        write(buf, "('U+',Z4.4)") row_cp(id)
      else
        write(buf, "('U+',Z5.5)") row_cp(id)
      end if
      call gtk_label_set_text(widget, trim(buf) // c_null_char)
      code_lbl(id) = widget
    case (2)
      write(buf, "(I0)") row_nb(id)
      call gtk_label_set_text(widget, trim(buf) // c_null_char)
      bytes_lbl(id) = widget
    end select
  end subroutine right_bind

  !---------------------------------------------------------------------------
  ! "changed" signal of the editable GtkText of the "Character" column
  ! (user_data = the GtkListItem).
  !
  ! IMPORTANT: never call gtk_editable_set_text() from this handler (for
  ! example to normalize the cell to a single character): it would happen
  ! during a user action, and GTK emits warnings ("Cannot begin irreversible
  ! action while in user action") and crashes. Extra characters entered by
  ! the user are simply ignored; the cell is normalized to the single stored
  ! character at the next bind of the row (e.g. after scrolling).
  !---------------------------------------------------------------------------
  subroutine char_changed(editable, listitem) bind(c)
    type(c_ptr), value, intent(in) :: editable, listitem
    type(c_ptr) :: item
    integer :: id, nb, slen, i
    integer(c_int32_t) :: cp
    character(len=64, kind=c_char) :: fstr
    character(len=16) :: buf

    item = gtk_list_item_get_item(listitem)   ! borrowed reference: no unref
    if (.not. c_associated(item)) return
    id = item_id(item)
    if (id < 1) return

    call cptr_to_fstr(gtk_editable_get_text(editable), fstr, slen)
    if (slen == 0) return    ! empty input: keep the previous character

    ! Decode the first character of the buffer (UTF-8 -> code point):
    cp = g_utf8_get_char(trim(fstr) // c_null_char)

    if (slen > utf8_len(cp)) then
      ! Several characters in the buffer: the new one is usually the last
      ! one (typed at the caret, often at the end) unless the first one
      ! has been changed (typed at the beginning, or selection replaced):
      if (cp == row_cp(id)) then
        ! Find the beginning of the last UTF-8 character of the buffer:
        i = slen
        do while (i > 1 .and. iachar(fstr(i:i)) >= 128 &
             & .and. iachar(fstr(i:i)) < 192)
          i = i - 1    ! skip the continuation bytes of that character
        end do
        cp = g_utf8_get_char(fstr(i:slen) // c_null_char)
      end if
      ! Else: the first character is the new one, keep it.
    end if

    nb = utf8_len(cp)

    if (cp /= row_cp(id)) then
      row_cp(id) = cp
      row_nb(id) = nb
      ! Refresh the other columns of that row. It is safe to use those
      ! labels: they have just been bound, since the user is editing
      ! that very row.
      if (c_associated(code_lbl(id))) then
        if (cp < 65536_c_int32_t) then
          write(buf, "('U+',Z4.4)") cp
        else
          write(buf, "('U+',Z5.5)") cp
        end if
        call gtk_label_set_text(code_lbl(id), trim(buf) // c_null_char)
      end if
      if (c_associated(bytes_lbl(id))) then
        write(buf, "(I0)") nb
        call gtk_label_set_text(bytes_lbl(id), trim(buf) // c_null_char)
      end if
    end if
  end subroutine char_changed

  !===========================================================================
  ! "clicked" signal of the "Remove selected block" button: remove the
  ! block currently selected in the left panel from the blocks data, then
  ! rebuild the whole left list.
  !===========================================================================
  subroutine remove_block(but, gdata) bind(c)
    type(c_ptr), value, intent(in) :: but, gdata
    type(c_ptr) :: row, item
    integer :: id, b, k

    ! The currently selected row of the left panel (a GtkTreeListRow,
    ! borrowed reference: no unref):
    row = gtk_single_selection_get_selected_item(left_sel)
    if (.not. c_associated(row)) return
    item = gtk_tree_list_row_get_item(row)        ! full reference
    id = item_id(item)
    call g_object_unref(item)
    if (id < 1) return

    if (reg_kind(id) /= 1) then
      print *, "Please select a block (not a category header) to remove."
      return
    end if

    b = reg_blk(id)
    print "('Removed Unicode block: ', A)", trim(blk_names(b))

    ! Compact the blocks arrays:
    do k = b, nblk-1
      blk_names(k)   = blk_names(k+1)
      blk_cat(k)     = blk_cat(k+1)
      blk_n(k)       = blk_n(k+1)
      blk_cp(k, 1:MAX_CHARS) = blk_cp(k+1, 1:MAX_CHARS)
    end do
    nblk = nblk - 1

    call rebuild_left_list()
  end subroutine remove_block

  !===========================================================================
  ! "clicked" signal of the Quit button.
  !===========================================================================
  subroutine my_destroy(widget, gdata) bind(c)
    type(c_ptr), value, intent(in) :: widget, gdata
    print *, "Exit called"
    call gtk_window_destroy(ihwin)
  end subroutine my_destroy

  !===========================================================================
  ! "activate" signal of the application: the GUI is defined here.
  !===========================================================================
  subroutine activate(app, gdata) bind(c)
    type(c_ptr), value, intent(in) :: app, gdata
    character(len=32) :: titles(0:2)
    integer(c_int) :: widths(0:2)
    type(c_ptr) :: factory, col
    integer :: j

    call init_blocks()

    ! Create the window that will hold the widget system:
    ihwin = gtk_application_window_new(app)
    call gtk_window_set_title(ihwin, "Unicode browser" // c_null_char)
    call gtk_window_set_default_size(ihwin, 600_c_int, 600_c_int)

    ! A vertical box to pack the widgets:
    base = hl_gtk_box_new()
    call gtk_window_set_child(ihwin, base)

    ! A horizontal paned widget: the blocks list on the left, the
    ! character table on the right:
    pane = gtk_paned_new(GTK_ORIENTATION_HORIZONTAL)

    ! -- Left panel: the GtkListView of the Unicode blocks -------------------
    factory = gtk_signal_list_item_factory_new()
    call g_signal_connect(factory, "setup" // c_null_char, &
         & c_funloc(left_setup), c_null_ptr)
    call g_signal_connect(factory, "bind" // c_null_char, &
         & c_funloc(left_bind), c_null_ptr)
    left_view = gtk_list_view_new(c_null_ptr, factory)  ! model set later

    left_scroll = gtk_scrolled_window_new()
    call gtk_scrolled_window_set_policy(left_scroll, GTK_POLICY_AUTOMATIC, &
         & GTK_POLICY_AUTOMATIC)
    call gtk_scrolled_window_set_child(left_scroll, left_view)
    call gtk_paned_set_start_child(pane, left_scroll)

    ! -- Right panel: the GtkColumnView --------------------------------------
    right_view = gtk_column_view_new(c_null_ptr)        ! model set later
    titles(0) = "Character"
    titles(1) = "Code"
    titles(2) = "Bytes (UTF-8)"
    widths = [100_c_int, 110_c_int, 110_c_int]

    do j = 0, 2
      ! A GtkSignalListItemFactory with its "setup" and "bind" callbacks:
      factory = gtk_signal_list_item_factory_new()
      call g_signal_connect(factory, "setup" // c_null_char, &
           & c_funloc(right_setup), c_loc(colnum(j)))
      call g_signal_connect(factory, "bind" // c_null_char, &
           & c_funloc(right_bind), c_loc(colnum(j)))

      col = gtk_column_view_column_new(trim(titles(j)) // c_null_char, factory)
      call gtk_column_view_column_set_resizable(col, TRUE)
      call gtk_column_view_column_set_fixed_width(col, widths(j))
      call gtk_column_view_append_column(right_view, col)
    end do

    right_scroll = gtk_scrolled_window_new()
    call gtk_scrolled_window_set_policy(right_scroll, GTK_POLICY_AUTOMATIC, &
         & GTK_POLICY_AUTOMATIC)
    call gtk_scrolled_window_set_child(right_scroll, right_view)
    call gtk_paned_set_end_child(pane, right_scroll)
    call gtk_paned_set_position(pane, 230_c_int)

    call gtk_widget_set_vexpand(pane, TRUE)
    call hl_gtk_box_pack(base, pane)
    ! hl_gtk_box_pack() passes its "fill" argument (default TRUE = 1) to
    ! gtk_widget_set_valign(), but 1 is GTK_ALIGN_START in the GtkAlign
    ! enum: the paned widget would stay at its natural height, at the top
    ! of the window. Restore GTK_ALIGN_FILL so that it occupies the whole
    ! available height:
    call gtk_widget_set_valign(pane, GTK_ALIGN_FILL)

    ! -- Bottom row: the notice label and the two buttons --------------------
    bottom = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, 5_c_int)

    lbl = gtk_label_new("The ""Character"" column is editable" // c_null_char)
    call gtk_box_append(bottom, lbl)

    ! An expanding spacer to push the buttons to the right:
    spacer = gtk_label_new(c_null_char)
    call gtk_widget_set_hexpand(spacer, TRUE)
    call gtk_box_append(bottom, spacer)

    rbut = hl_gtk_button_new("Remove selected block" // c_null_char, &
         & clicked=c_funloc(remove_block), &
         & tooltip="Remove the block selected in the left panel" // c_null_char)
    call gtk_box_append(bottom, rbut)

    qbut = hl_gtk_button_new("Quit" // c_null_char, clicked=c_funloc(my_destroy))
    call gtk_box_append(bottom, qbut)

    call hl_gtk_box_pack(base, bottom, expand=FALSE)

    ! Fill the left list; selecting the first block will load the table:
    call rebuild_left_list()

    ! Realize the window:
    call gtk_widget_show(ihwin)
  end subroutine activate

end module unicode_handlers
