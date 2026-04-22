# Figures

This directory holds figure assets for the thesis build. The recommended
approach is to create **symlinks** pointing to your upstream paper figure
directories:

    ln -s ../../my_paper/results/figures figures/paper1

Then add `{figures/paper1/}` to the `\graphicspath` fence in `preamble.tex`.

Symlinks keep figures up-to-date without copying. For archival builds,
you can copy figures here instead.

The `example/figures/` directory contains demo figures for the out-of-box build.
