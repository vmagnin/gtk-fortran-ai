# gtk-fortran-ai

In this repository, you will find a collection of gtk-fortran examples essentially generated with AI tools such as Mistral AI and ChatGPT. They are under MIT license.

They were tested under Linux. I have reviewed the code, but not every detail. They must be considered as proofs of concept related to the use of GTK widgets or fpm dependencies.

Most examples runs in MSYS2/Windows11, except `GtkGLArea`, `gtkvideo_player` and `foresight_weierstrass`, for the moment.


## The applications

Each application is in a directory and has its own `README.md` explaining how to build it and how it functions:

* `gtkvideo_player`: a minimal video player written in Fortran using GTK 4 and GStreamer. It opens a window with a video widget and a button that shows a native
file chooser dialog, then plays the selected video file — sound included.
* `GtkGLArea`: this example demonstrates how to use OpenGL inside a gtk-fortran application, using the [GtkGLArea](https://docs.gtk.org/gtk4/class.GLArea.html) widget. It displays a coloured 3D triangle that continuously rotates around the X, Y, and Z axes.
* `sierpinski_gdktexture`: demonstrates the use of [GdkTexture](https://docs.gtk.org/gdk4/class.Texture.html) to display a Sierpinski triangle with a smooth color gradient.
* `unicode_browser`: a small Unicode character browser demonstrating the two modern list widgets of GTK 4, `GtkListView` and `GtkColumnView`.
* `plplot_weierstrass`: an example showing how to embed a PLplot graph in a gtk-fortran application, without using its High Level (HL) library.
* `fplotlib_weierstrass `: computes the [Weierstrass function](https://en.wikipedia.org/wiki/Weierstrass_function_(nowhere-differentiable_function)), plots it with the [fplotlib](https://github.com/fortran-lang/fplotlib) library, and displays the plot in a GTK4 window.
* `foresight_weierstrass`: computes the Weierstrass function, renders it as an SVG with the [foresight](https://github.com/szaghi/foresight) fpm library, and displays the plot in a GTK4 window.

You can see the windows of those apps in the `screenshots/` directory.

## Installation

### Dependencies

For all examples, you will need:
- The Fortran Package Manager [fpm](https://fpm.fortran-lang.org)
- git (fpm uses it to clone the gtk-fortran dependency)
- a Fortran compiler (gfortran, flang...)
- GTK 4 and its development files (e.g. `sudo apt install libgtk-4-dev` on Debian/Ubuntu)

Some examples have other dependencies which are listed in their `README.md`.

See https://github.com/vmagnin/gtk-fortran/wiki#installation-and-building for more information on using gtk-fortran on Linux, MSYS2/Windows, macOS and FreeBSD.

### Compiling and running the apps

Typically (except for a few examples), you just need to type in your terminal:

```bash
fpm run
```

gtk-fortran will be cloned and built automatically by fpm.

## References

* Official GTK documentation: https://docs.gtk.org/

## Citing gtk-fortran

You can acknowledge the use of gtk-fortran by citing this paper:

* Vincent MAGNIN, James TAPPIN, Jens HUNGER, Jerry DE LISLE, "gtk-fortran: a GTK+ binding to build Graphical User Interfaces in Fortran", _Journal of Open Source Software,_ 4(34), 1109, 12th January 2019, [https://doi.org/10.21105/joss.01109](https://doi.org/10.21105/joss.01109)

## License

This project is distributed under MIT License. See the [LICENSE](LICENSE) file.
