# Weierstrass Function — gtk-fortran and PLplot

A small Fortran example showing how to embed a PLplot graph in a gtk-fortran application, without using the gtk-fortran High Level (HL) library.

The program plots a finite approximation of the Weierstrass function and
provides buttons to save the graph as a PNG image or an SVG document.

> **Generated with a ChatGPT free account** with prompts that can be resumed here:
```txt
The program will plot the Weierstrass function (with a=0.5 and b=3):
https://en.wikipedia.org/wiki/Weierstrass_function_(nowhere-differentiable_function)
in the [-3 ; +3] range, using [https://github.com/vmagnin/gtk-fortran](https://github.com/vmagnin/gtk-fortran) (branch gtk4) and PLplot. It will not use the gtk-fortran HL  library. It will be published with MIT license.
The background of the graphics will be white. The plot will be dark blue, all labels in black, and the frame and axis in black. Add a backup of the image: as a PNG, and as a SVG if possible.
The project will be built with the Fortran Package Manager [fpm](https://fpm.fortran-lang.org).
```

## Features

- Uses PLplot for the scientific plot.
- Uses Cairo for on-screen rendering and PNG/SVG export.
- Does not use gtk-fortran HL modules or `plplot_extra`.

## The Weierstrass function

The classical Weierstrass function is defined by the infinite series

\[
W(x) = \sum_{n=0}^{\infty} a^n \cos(\pi b^n x),
\]

with the parameters

\[
a = 0.5,\qquad b = 3.
\]

The example plots the function over

\[
-3 \leq x \leq 3.
\]

An infinite series cannot be evaluated directly, so the program uses its
eight-term partial sum:

\[
W_8(x) = \sum_{n=0}^{7} 0.5^n \cos(\pi\,3^n x).
\]

Since the absolute value of each cosine is at most one, the omitted tail is
bounded by

\[
\left|W(x)-W_8(x)\right|
\leq \sum_{n=8}^{\infty} 0.5^n
= 0.0078125.
\]

The curve is sampled at 120,001 points. The displayed vertical range is
fixed to \([-2.1, 2.1]\).

## How it works

The source is intentionally kept small and uses the low-level GTK 4 drawing
API:

1. `activate()` creates a `GtkApplicationWindow`, a `GtkDrawingArea`, and
   two buttons.
2. `gtk_drawing_area_set_draw_func()` registers `draw_callback()`.
3. GTK calls `draw_callback()` when the drawing area needs to be drawn. GTK
   passes a Cairo context to this callback.
4. `draw_weierstrass()` initializes PLplot with the `extcairo` driver and
   connects the Cairo context to PLplot using `pl_cmd(PLESC_DEVINIT, ...)`.
5. `plot_function()` computes the partial sum and draws it with PLplot.
6. `plend()` finishes the PLplot page before GTK releases the Cairo context.

The Cairo context passed to the GTK drawing callback is borrowed from GTK:
the program uses it only during that callback and does not keep it for later use.

### Saving PNG and SVG files

The **Save PNG** and **Save SVG** buttons call the same plotting routine used
for the on-screen graph:

- PNG output uses a Cairo image surface.
- SVG output uses a Cairo SVG vector surface.

The files are written to the application's **current working directory**:

- `weierstrass.png`
- `weierstrass.svg`

Each save operation redraws the plot at the most recently reported drawing
area dimensions.

### Why there is no `plplot_extra` dependency

PLplot's `pl_cmd()` entry point is declared locally in the source with
`ISO_C_BINDING` and `BIND(C)`. This avoids importing the gtk-fortran
`plplot_extra` module. The application therefore uses the gtk-fortran Core
bindings, together with the regular PLplot Fortran and C libraries.

## Requirements

You need:

- The Fortran Package Manager [fpm](https://fpm.fortran-lang.org).
- git (fpm uses it to clone the gtk-fortran dependency).
- A Fortran compiler, such as GNU Fortran (`gfortran`).
- GTK 4 development files.
- PLplot development files with the Fortran bindings.
- The PLplot Cairo driver, including the `extcairo` driver.
- `pkg-config`.

## How to compile and execute

From the directory of the project, type:

```sh
fpm run --flag "$(pkg-config --cflags --libs plplot plplot-fortran)"
```

In MSYS2/Windows, type:

```sh
fpm run --flag "$(pkg-config --cflags --libs plplot plplot-fortran | sed 's/-lmingw32//g')"
```

Filtering the -lmingw32 option from the PLplot pkg-config output is necessary to avoid a compilation error.

![gtk-fortran & PLplot: Weierstrass function](../screenshots/plplot_weierstrass.png)

## License

This example is distributed under the MIT License.

This MIT notice applies to this example's own source and documentation. GTK, gtk-fortran, PLplot, Cairo, and their other dependencies remain subject to their respective licenses and terms.

## Acknowledging and citing gtk-fortran

If you use gtk-fortran in your work, please cite the following publication:

> Vincent MAGNIN, James TAPPIN, Jens HUNGER, Jerry DE LISLE,
> "gtk-fortran: a GTK+ binding to build Graphical User Interfaces in Fortran",
> *Journal of Open Source Software*, 4(34), 1109, 12th January 2019,
> [https://doi.org/10.21105/joss.01109](https://doi.org/10.21105/joss.01109).

[Read the paper (PDF)](https://joss.theoj.org/papers/10.21105/joss.01109.pdf).

## Links

- [gtk-fortran — GTK 4 branch](https://github.com/vmagnin/gtk-fortran/tree/gtk4)
- [gtk-fortran — Installation guide](https://github.com/vmagnin/gtk-fortran/wiki/Installation)
- [gtk-fortran — PLplot integration](https://github.com/vmagnin/gtk-fortran/wiki/PLplot-integration)
- [PLplot](https://plplot.sourceforge.net/)
- [Cairo](https://www.cairographics.org/)
- [Weierstrass function](https://en.wikipedia.org/wiki/Weierstrass_function_(nowhere-differentiable_function))
