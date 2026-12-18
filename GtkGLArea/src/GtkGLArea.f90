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

module gl_api
    use iso_c_binding
    implicit none

    ! OpenGL constants
    integer(c_int), parameter :: GL_VERTEX_SHADER   = 35633
    integer(c_int), parameter :: GL_FRAGMENT_SHADER = 35632
    integer(c_int), parameter :: GL_COMPILE_STATUS  = 35713
    integer(c_int), parameter :: GL_LINK_STATUS     = 35714
    integer(c_int), parameter :: GL_ARRAY_BUFFER    = 34962
    integer(c_int), parameter :: GL_STATIC_DRAW     = 35044
    integer(c_int), parameter :: GL_FLOAT           = 5126
    integer(c_int), parameter :: GL_TRIANGLES       = 4
    integer(c_int), parameter :: GL_DEPTH_TEST      = 2929
    integer(c_int), parameter :: GL_COLOR_BUFFER_BIT = int(Z'00004000', c_int)
    integer(c_int), parameter :: GL_DEPTH_BUFFER_BIT = int(Z'00000100', c_int)

    interface
        ! Shaders
        function glCreateShader(shader_type) bind(C, name="glCreateShader") result(shader)
            import c_int
            integer(c_int), value :: shader_type
            integer(c_int) :: shader
        end function

        subroutine glShaderSource(shader, count, source, length) bind(C, name="glShaderSource")
            import c_int, c_ptr
            integer(c_int), value :: shader, count
            type(c_ptr), value :: source, length
        end subroutine

        subroutine glCompileShader(shader) bind(C, name="glCompileShader")
            import c_int
            integer(c_int), value :: shader
        end subroutine

        subroutine glGetShaderiv(shader, pname, params) bind(C, name="glGetShaderiv")
            import c_int
            integer(c_int), value :: shader, pname
            integer(c_int) :: params
        end subroutine

        subroutine glDeleteShader(shader) bind(C, name="glDeleteShader")
            import c_int
            integer(c_int), value :: shader
        end subroutine

        ! GLSL programs
        function glCreateProgram() bind(C, name="glCreateProgram") result(program)
            import c_int
            integer(c_int) :: program
        end function

        subroutine glAttachShader(program, shader) bind(C, name="glAttachShader")
            import c_int
            integer(c_int), value :: program, shader
        end subroutine

        subroutine glLinkProgram(program) bind(C, name="glLinkProgram")
            import c_int
            integer(c_int), value :: program
        end subroutine

        subroutine glGetProgramiv(program, pname, params) bind(C, name="glGetProgramiv")
            import c_int
            integer(c_int), value :: program, pname
            integer(c_int) :: params
        end subroutine

        subroutine glUseProgram(program) bind(C, name="glUseProgram")
            import c_int
            integer(c_int), value :: program
        end subroutine

        subroutine glDeleteProgram(program) bind(C, name="glDeleteProgram")
            import c_int
            integer(c_int), value :: program
        end subroutine

        function glGetUniformLocation(program, name) bind(C, name="glGetUniformLocation") result(location)
            import c_int, c_ptr
            integer(c_int), value :: program
            type(c_ptr), value :: name
            integer(c_int) :: location
        end function

        subroutine glUniform1f(location, value) bind(C, name="glUniform1f")
            import c_int, c_float
            integer(c_int), value :: location
            real(c_float), value :: value
        end subroutine

        ! Vertex array objects and vertex buffer objects
        subroutine glGenVertexArrays(n, arrays) bind(C, name="glGenVertexArrays")
            import c_int
            integer(c_int), value :: n
            integer(c_int) :: arrays(*)
        end subroutine

        subroutine glBindVertexArray(array) bind(C, name="glBindVertexArray")
            import c_int
            integer(c_int), value :: array
        end subroutine

        subroutine glDeleteVertexArrays(n, arrays) bind(C, name="glDeleteVertexArrays")
            import c_int
            integer(c_int), value :: n
            integer(c_int) :: arrays(*)
        end subroutine

        subroutine glGenBuffers(n, buffers) bind(C, name="glGenBuffers")
            import c_int
            integer(c_int), value :: n
            integer(c_int) :: buffers(*)
        end subroutine

        subroutine glBindBuffer(target, buffer) bind(C, name="glBindBuffer")
            import c_int
            integer(c_int), value :: target, buffer
        end subroutine

        subroutine glBufferData(target, size, data, usage) bind(C, name="glBufferData")
            import c_int, c_intptr_t, c_ptr
            integer(c_int), value :: target, usage
            integer(c_intptr_t), value :: size
            type(c_ptr), value :: data
        end subroutine

        subroutine glDeleteBuffers(n, buffers) bind(C, name="glDeleteBuffers")
            import c_int
            integer(c_int), value :: n
            integer(c_int) :: buffers(*)
        end subroutine

        subroutine glVertexAttribPointer(index, size, typ, normalized, stride, pointer) &
            bind(C, name="glVertexAttribPointer")
            import c_int, c_ptr
            integer(c_int), value :: index, size, typ, normalized, stride
            type(c_ptr), value :: pointer
        end subroutine

        subroutine glEnableVertexAttribArray(index) bind(C, name="glEnableVertexAttribArray")
            import c_int
            integer(c_int), value :: index
        end subroutine

        ! Rendering
        subroutine glEnable(cap) bind(C, name="glEnable")
            import c_int
            integer(c_int), value :: cap
        end subroutine

        subroutine glClearColor(r, g, b, a) bind(C, name="glClearColor")
            import c_float
            real(c_float), value :: r, g, b, a
        end subroutine

        subroutine glClear(mask) bind(C, name="glClear")
            import c_int
            integer(c_int), value :: mask
        end subroutine

        subroutine glDrawArrays(mode, first, count) bind(C, name="glDrawArrays")
            import c_int
            integer(c_int), value :: mode, first, count
        end subroutine
    end interface
end module gl_api

module triangle_demo
    use iso_c_binding
    use gtk
    use gl_api
    implicit none

    ! OpenGL object identifiers
    integer(c_int) :: vao = 0
    integer(c_int) :: vbo = 0
    integer(c_int) :: shader_program = 0

    ! Animation angles and GLSL uniform locations
    real(c_float) :: angleX = 0.0_c_float
    real(c_float) :: angleY = 0.0_c_float
    real(c_float) :: angleZ = 0.0_c_float
    integer(c_int) :: angleX_location = -1
    integer(c_int) :: angleY_location = -1
    integer(c_int) :: angleZ_location = -1
    logical :: gl_initialized = .false.

    ! Each vertex stores position (XYZ) followed by color (RGB)
    real(c_float), target :: vertices(18) = [ &
         0.0_c_float,  0.9_c_float,  0.0_c_float, &
         1.0_c_float,  0.0_c_float,  0.0_c_float, &
        -0.8_c_float, -0.7_c_float, -0.5_c_float, &
         0.0_c_float,  1.0_c_float,  0.0_c_float, &
         0.8_c_float, -0.7_c_float,  0.5_c_float, &
         0.0_c_float,  0.0_c_float,  1.0_c_float ]

contains
    ! Convert a Fortran string to a null-terminated C character array
    subroutine make_c_string(source, destination)
        character(len=*), intent(in) :: source
        character(kind=c_char), allocatable, target, intent(out) :: destination(:)
        integer :: i, n

        n = len_trim(source)
        allocate(destination(n + 1))
        do i = 1, n
            destination(i) = source(i:i)
        end do
        destination(n + 1) = c_null_char
    end subroutine make_c_string

    ! Compile a GLSL shader
    function compile_shader(source, shader_type) result(shader)
        character(len=*), intent(in) :: source
        integer(c_int), intent(in) :: shader_type
        integer(c_int) :: shader, status
        character(kind=c_char), allocatable, target :: csource(:)
        type(c_ptr), target :: source_pointer

        call make_c_string(source, csource)
        shader = glCreateShader(shader_type)
        source_pointer = c_loc(csource(1))
        call glShaderSource(shader, 1_c_int, c_loc(source_pointer), c_null_ptr)
        call glCompileShader(shader)
        call glGetShaderiv(shader, GL_COMPILE_STATUS, status)
        if (status == 0) then
            print *, "ERROR: GLSL shader compilation failed."
            call glDeleteShader(shader)
            shader = 0
        end if
    end function compile_shader

    ! Create shaders, the GLSL program, and vertex buffers
    subroutine init_opengl()
        integer(c_int) :: vertex_shader, fragment_shader, status
        integer(c_int) :: ids(1)
        integer(c_intptr_t) :: buffer_size
        type(c_ptr) :: offset
        character(kind=c_char), allocatable, target :: cname(:)
        type(c_ptr), target :: name_pointer

        ! Vertex shader: rotate the triangle around X, Y, and Z
        character(len=*), parameter :: vertex_source = &
            "#version 330 core" // achar(10) // &
            "layout(location=0) in vec3 aPosition;" // achar(10) // &
            "layout(location=1) in vec3 aColor;" // achar(10) // &
            "out vec3 vColor;" // achar(10) // &
            "uniform float angleX;" // achar(10) // &
            "uniform float angleY;" // achar(10) // &
            "uniform float angleZ;" // achar(10) // &
            "void main() {" // achar(10) // &
            " float cx=cos(angleX);" // achar(10) // &
            " float sx=sin(angleX);" // achar(10) // &
            " float cy=cos(angleY);" // achar(10) // &
            " float sy=sin(angleY);" // achar(10) // &
            " float cz=cos(angleZ);" // achar(10) // &
            " float sz=sin(angleZ);" // achar(10) // &
            " vec3 p=aPosition;" // achar(10) // &
            " p=vec3(p.x,cx*p.y-sx*p.z,sx*p.y+cx*p.z);" // achar(10) // &
            " p=vec3(cy*p.x+sy*p.z,p.y,-sy*p.x+cy*p.z);" // achar(10) // &
            " p=vec3(cz*p.x-sz*p.y,sz*p.x+cz*p.y,p.z);" // achar(10) // &
            " float z=p.z-3.0;" // achar(10) // &
            " float n=0.1;" // achar(10) // &
            " float f=10.0;" // achar(10) // &
            " float depth=((f+n)/(n-f))*z+(2.0*f*n/(n-f));" // achar(10) // &
            " gl_Position=vec4(1.8*p.x,1.8*p.y,depth,-z);" // achar(10) // &
            " vColor=aColor;" // achar(10) // &
            "}"

        ! Fragment shader: output the interpolated vertex color
        character(len=*), parameter :: fragment_source = &
            "#version 330 core" // achar(10) // &
            "in vec3 vColor;" // achar(10) // &
            "out vec4 fragColor;" // achar(10) // &
            "void main() {" // achar(10) // &
            " fragColor=vec4(vColor,1.0);" // achar(10) // &
            "}"

        ! Compile both shaders
        vertex_shader = compile_shader(vertex_source, GL_VERTEX_SHADER)
        if (vertex_shader == 0) return
        fragment_shader = compile_shader(fragment_source, GL_FRAGMENT_SHADER)
        if (fragment_shader == 0) then
            call glDeleteShader(vertex_shader)
            return
        end if

        ! Link the GLSL program
        shader_program = glCreateProgram()
        call glAttachShader(shader_program, vertex_shader)
        call glAttachShader(shader_program, fragment_shader)
        call glLinkProgram(shader_program)
        call glDeleteShader(vertex_shader)
        call glDeleteShader(fragment_shader)
        call glGetProgramiv(shader_program, GL_LINK_STATUS, status)
        if (status == 0) then
            print *, "ERROR: GLSL program linking failed."
            call glDeleteProgram(shader_program)
            shader_program = 0
            return
        end if

        ! Get the locations of the rotation uniforms
        call make_c_string("angleX", cname)
        name_pointer = c_loc(cname(1))
        angleX_location = glGetUniformLocation(shader_program, name_pointer)
        call make_c_string("angleY", cname)
        name_pointer = c_loc(cname(1))
        angleY_location = glGetUniformLocation(shader_program, name_pointer)
        call make_c_string("angleZ", cname)
        name_pointer = c_loc(cname(1))
        angleZ_location = glGetUniformLocation(shader_program, name_pointer)

        ! Create and bind the vertex array object
        call glGenVertexArrays(1_c_int, ids)
        vao = ids(1)
        call glBindVertexArray(vao)

        ! Create and fill the vertex buffer object
        call glGenBuffers(1_c_int, ids)
        vbo = ids(1)
        call glBindBuffer(GL_ARRAY_BUFFER, vbo)
        buffer_size = int(size(vertices), c_intptr_t) * &
                      int(c_sizeof(vertices(1)), c_intptr_t)
        call glBufferData(GL_ARRAY_BUFFER, buffer_size, c_loc(vertices(1)), GL_STATIC_DRAW)

        ! Attribute 0: vertex position (XYZ)
        offset = c_null_ptr
        call glVertexAttribPointer(0_c_int, 3_c_int, GL_FLOAT, 0_c_int, 24_c_int, offset)
        call glEnableVertexAttribArray(0_c_int)

        ! Attribute 1: vertex color (RGB)
        offset = transfer(12_c_intptr_t, c_null_ptr)
        call glVertexAttribPointer(1_c_int, 3_c_int, GL_FLOAT, 0_c_int, 24_c_int, offset)
        call glEnableVertexAttribArray(1_c_int)

        ! Enable depth testing
        call glEnable(GL_DEPTH_TEST)
        call glBindVertexArray(0_c_int)
        gl_initialized = .true.
        print *, "OpenGL initialized."
        print *, "VAO:", vao
        print *, "VBO:", vbo
        print *, "GLSL program:", shader_program
    end subroutine init_opengl

    ! GtkGLArea realize signal: make the context current and initialize OpenGL
    subroutine on_realize(area, data) bind(C)
        type(c_ptr), value :: area, data
        type(c_ptr) :: err

        call gtk_gl_area_make_current(area)
        err = gtk_gl_area_get_error(area)
        if (c_associated(err)) then
            print *, "ERROR: could not create the OpenGL context."
            return
        end if
        call init_opengl()
    end subroutine on_realize

    ! GtkGLArea render signal: clear the buffers and draw the triangle
    function on_render(area, context, data) result(ok) bind(C)
        type(c_ptr), value :: area, context, data
        integer(c_int) :: ok

        ok = 1_c_int
        if (.not. gl_initialized) return

        call glClearColor(0.05_c_float, 0.10_c_float, 0.25_c_float, 1.0_c_float)
        call glClear(ior(GL_COLOR_BUFFER_BIT, GL_DEPTH_BUFFER_BIT))
        call glUseProgram(shader_program)
        call glUniform1f(angleX_location, angleX)
        call glUniform1f(angleY_location, angleY)
        call glUniform1f(angleZ_location, angleZ)
        call glBindVertexArray(vao)
        call glDrawArrays(GL_TRIANGLES, 0_c_int, 3_c_int)
        call glBindVertexArray(0_c_int)
    end function on_render

    ! GTK frame-clock callback: update the angles and request another frame
    function on_tick(widget, clock, data) result(continue) bind(C)
        type(c_ptr), value :: widget, clock, data
        integer(c_int) :: continue
        real(c_float), parameter :: pi = 3.14159265358979323846_c_float

        ! Rotation increments are measured per frame
        angleX = modulo(angleX + 0.012_c_float, 2.0_c_float * pi)
        angleY = modulo(angleY + 0.018_c_float, 2.0_c_float * pi)
        angleZ = modulo(angleZ + 0.009_c_float, 2.0_c_float * pi)
        call gtk_gl_area_queue_render(widget)
        continue = 1_c_int
    end function on_tick

    ! GtkGLArea unrealize signal: release resources while the context is current
    subroutine on_unrealize(area, data) bind(C)
        type(c_ptr), value :: area, data
        integer(c_int) :: ids(1)

        call gtk_gl_area_make_current(area)
        if (c_associated(gtk_gl_area_get_error(area))) return

        if (vbo /= 0) then
            ids(1) = vbo
            call glDeleteBuffers(1_c_int, ids)
            vbo = 0
        end if
        if (vao /= 0) then
            ids(1) = vao
            call glDeleteVertexArrays(1_c_int, ids)
            vao = 0
        end if
        if (shader_program /= 0) then
            call glDeleteProgram(shader_program)
            shader_program = 0
        end if
        gl_initialized = .false.
        print *, "OpenGL resources released."
    end subroutine on_unrealize

    ! Create the GTK window and its OpenGL drawing area
    subroutine activate(app, data) bind(C)
        type(c_ptr), value :: app, data
        type(c_ptr) :: window, area
        integer(c_int) :: tick_id

        window = gtk_application_window_new(app)
        call gtk_window_set_title(window, "Triangle 3D - gtk-fortran / OpenGL" // c_null_char)
        call gtk_window_set_default_size(window, 800, 600)
        area = gtk_gl_area_new()
        call gtk_gl_area_set_required_version(area, 3, 3)
        call gtk_gl_area_set_has_depth_buffer(area, TRUE)

        ! Connect GtkGLArea signals
        call g_signal_connect(area, "realize" // c_null_char, c_funloc(on_realize), c_null_ptr)
        call g_signal_connect(area, "render" // c_null_char, c_funloc(on_render), c_null_ptr)
        call g_signal_connect(area, "unrealize" // c_null_char, c_funloc(on_unrealize), c_null_ptr)

        ! Start continuous animation using the GTK frame clock
        tick_id = gtk_widget_add_tick_callback(area, c_funloc(on_tick), &
                                               c_null_ptr, c_null_funptr)
        call gtk_window_set_child(window, area)
        call gtk_window_present(window)
    end subroutine activate
end module triangle_demo
