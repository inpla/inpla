# -------------------------------------------------
# parallel_width.plt
#
# Plot the parallel width of each round (step) as a horizontal bar chart,
# from an execution profile produced by Inpla.
#
# This script visualises:
#   - number of active pairs executed per step (horizontal bars)
#       x axis (top)  : parallel width  (exec(<num>) column)
#       y axis (left) : parallel depth  (step = round number, top to bottom)
#   - total work and parallel depth (summary text in the figure)
#
# Expected CSV header:
#   step,exec(<num>),stacked,agents,rule1,rule2,...
#
# Basic usage:
#   $ gnuplot parallel_width.plt
#
# Example:
#   $ ./inpla -f add1.in -s 0 2> tmp.csv
#   $ gnuplot -e "file='tmp.csv'; outfile='add1_width.png'; title_text='(a+b)+c'" parallel_width.plt
#
# Main parameters (same names as parallel_analysis.plt where applicable):
#   file        : input CSV file        (default: "tmp.csv")
#   outfile     : output figure file    (default: "width.pdf")
#   title_text  : plot title            (default: "" = none)
#   show_title  : 1 = show the title, 0 = hide it (default: 1)
#                 With 0 (or an empty title_text) no space is reserved for
#                 the title, so the plot area becomes taller.
#   fig_w       : figure width          (default: 3.5)
#   fig_h       : figure height         (default: 4.0)
#   font_size   : base font size in pt  (default: 7)
#                 (the same size is used for PNG, PDF and EPS)
#   title_size  : font size of the title (default: same as font_size)
#   vec_fontscale : font scale for EPS/PDF output (default: 1.0). Increase it
#                 (e.g. 1.5) if text in EPS/PDF looks smaller than font_size.
#   png_dpi     : DPI used for PNG      (default: 200)
#   x_max       : maximum of the width axis (horizontal, top)
#   x_step      : tick step of the width axis
#   y_max       : maximum of the depth axis (vertical, steps)
#   y_step      : tick step of the depth axis
#
# Additional parameters:
#   col         : column used as the bar length (default: 2 = exec(<num>))
#   bar_h       : bar thickness, 0-1 (default: 0.5)
#   bar_color   : bar color             (default: "black")
#   show_note   : 1 = show "Total work / Parallel depth / Terminated"
#                 text in the figure    (default: 0)
#   xlabel_text : label of the horizontal axis (top)
#                 (default: "Executions per round")
#   ylabel_text : label of the vertical axis (left)
#                 (default: "Round")
#   title_mt    : margin above the title, in units of title_size (default: 1.0)
#   title_mb    : margin below the title, in units of title_size (default: 0.8)
#   x2_band     : height of the band occupied by the top-axis label and
#                 tick numbers, in character heights (default: 3.0).
#                 Increase it if the label is cut off at the top or
#                 overlaps the title; decrease it to remove extra space.
#   top_pad     : blank space above the top-axis label when no title is
#                 shown, in character heights (default: 0.3)
#   x2label_dy  : vertical shift of the top axis label in character heights;
#                 negative = down, toward the axis (default: -0.3)
#   show_grid   : 1 = dashed vertical grid lines (default: 1)
#   grid_lw     : line width of the vertical grid lines (default: 3)
#   grid_dt     : dash type of the grid lines, 1 = solid, 2 = dashed,
#                 3 = dotted, 4 = dash-dot (default: 2)
#   show_end_line : 1 = draw a dashed horizontal line right below the last
#                   round to show where the execution terminated. It is drawn
#                   even when the depth equals y_max (the line then lies on
#                   the bottom edge of the plot).        (default: 1)
#
# Agents (second axis, optional):
#   show_agents : 1 = draw the number of live agents as a line, using a second
#                 horizontal axis at the bottom (default: 0 = off).
#                 The round axis (left) is shared with the bars.
#                 agents = 0 is at the left edge, the same as executions = 0,
#                 so the bars and the line share the same baseline. To keep
#                 the line clear of the bars, give a large x_max (e.g. 100):
#                 the bars then occupy the left part of the frame.
#   agents_col  : CSV column of the agent count (default: 4 = agents)
#   agents_label: label of the bottom axis      (default: "Agents")
#   agents_max  : maximum of the agents axis (default: auto)
#   agents_step : tick step of the agents axis (default: auto)
#                 Use the same agents_max (and x_max) in figures that are to
#                 be compared side by side.
#   agents_color: color of the line, tick labels and axis label
#                 (default: "black")
#   agents_lw   : line width of the agents line (default: 2)
#   agents_dt   : dash type of the agents line, 1 = solid (default: 1)
#   x1_band     : height of the band below the plot for the agents axis
#                 (tick numbers + label), in character heights (default: 3.3)
#   x1label_dy  : vertical shift of the agents axis label in character
#                 heights; positive = up, toward the axis (default: 0.3)
#
# Notes:
#   - The output format is selected automatically from the extension
#     of 'outfile' (.pdf, .png, .eps).
#   - CSV data from Inpla is typically written to STDERR.
#   - Use title_text instead of title to avoid clashes with
#     gnuplot's internal 'set title' command.
# -------------------------------------------------
reset
set datafile separator comma

# --------------------------------
# Named arguments and default values
# --------------------------------
if (!exists("file"))        file = "tmp.csv"
if (!exists("outfile"))     outfile = "width.pdf"
if (!exists("title_text"))  title_text = ""
if (!exists("show_title"))  show_title = 1
if (!exists("fig_w"))       fig_w = 3.5
if (!exists("fig_h"))       fig_h = 4.0
if (!exists("font_size"))   font_size = 7
if (!exists("title_size"))  title_size = font_size
if (!exists("vec_fontscale")) vec_fontscale = 1.0
if (!exists("png_dpi"))     png_dpi = 200
if (!exists("x_max"))       x_max = -1
if (!exists("x_step"))      x_step = -1
if (!exists("y_max"))       y_max = -1
if (!exists("y_step"))      y_step = -1
if (!exists("col"))         col = 2
if (!exists("bar_h"))       bar_h = 0.5
if (!exists("bar_color"))   bar_color = "black"
if (!exists("show_note"))   show_note = 0
if (!exists("show_grid"))   show_grid = 1
if (!exists("grid_lw"))     grid_lw = 3
if (!exists("grid_dt"))     grid_dt = 2
if (!exists("xlabel_text")) xlabel_text = "Executions per round"
if (!exists("ylabel_text")) ylabel_text = "Round"
if (!exists("title_mt"))    title_mt = 1.0
if (!exists("title_mb"))    title_mb = 0.8
if (!exists("x2_band"))     x2_band = 3.0
if (!exists("top_pad"))     top_pad = 0.3
if (!exists("x2label_dy"))  x2label_dy = -0.3
if (!exists("show_end_line")) show_end_line = 1
if (!exists("show_agents"))  show_agents = 0
if (!exists("agents_col"))   agents_col = 4
if (!exists("agents_label")) agents_label = "Agents"
if (!exists("agents_color")) agents_color = "black"
if (!exists("agents_lw"))    agents_lw = 2
if (!exists("agents_dt"))    agents_dt = 1
if (!exists("agents_max"))        agents_max = -1
if (!exists("agents_step"))       agents_step = -1
if (!exists("x1_band"))      x1_band = 3.3
if (!exists("x1label_dy"))   x1label_dy = 0.3

# --------------------------------
# Retrieve data summary
# --------------------------------
# Skip the header row when collecting statistics
stats file every ::1 nooutput
if (!exists("STATS_columns") || !exists("STATS_records") || STATS_records < 1) {
    print sprintf("Error: no valid numeric data rows found in %s", file)
    exit
}
nrows = STATS_records

# Column 1 = step : the last step is the parallel depth
stats file every ::1 using 1 nooutput
depth = int(STATS_max)

# Column 'col' = executions per step : sum = total work, max = peak width
stats file every ::1 using col nooutput
total_work = int(STATS_sum)
width_max  = STATS_max

# --------------------------------
# Axis ranges and tick steps
# --------------------------------
# Width axis (top): choose a tick step, then round the range up
# (Nested old-style "if" inside { } is not allowed in gnuplot, so ternaries are used)
if (x_step <= 0) {
    x_step = (width_max <= 10) ? 2 : (width_max <= 30) ? 5 : (width_max <= 60) ? 10 : \
             (width_max <= 120) ? 20 : (width_max <= 300) ? 50 : 100
}
actual_xmax = (x_max > 0) ? x_max : (int(width_max / x_step) + 1) * x_step

# Depth axis (left): thin out ticks as the number of steps grows
# The depth axis must always cover every round; if y_max is smaller than the
# parallel depth, the last rounds would be cut off, so y_max is raised.
actual_ymax = (y_max > depth) ? y_max : depth
if (y_max > 0 && y_max < depth) {
    print sprintf("Warning: y_max=%d is smaller than the parallel depth (%d); using %d", y_max, depth, depth)
}
if (y_step <= 0) {
    y_step = (actual_ymax <= 15) ? 1 : (actual_ymax <= 30) ? 2 : (actual_ymax <= 60) ? 5 : \
             (actual_ymax <= 120) ? 10 : (actual_ymax <= 240) ? 20 : (actual_ymax <= 600) ? 50 : 100
}

# Agents axis (bottom): used only when show_agents=1
agents_peak = 0
actual_amax = 1
if (show_agents) {
    stats file every ::1 using agents_col nooutput
    agents_peak = STATS_max
    if (agents_step <= 0) {
        agents_step = (agents_peak <= 10) ? 2 : (agents_peak <= 30) ? 5 : (agents_peak <= 60) ? 10 : \
                 (agents_peak <= 120) ? 20 : (agents_peak <= 300) ? 50 : (agents_peak <= 600) ? 100 : 200
    }
    actual_amax = (agents_max > 0) ? agents_max : (int(agents_peak / agents_step) + 1) * agents_step
}

# --------------------------------
# Auto-detect output format and set terminal
# --------------------------------
outlen = strlen(outfile)
is_png = (outlen >= 4 && substr(outfile, outlen-3, outlen) eq ".png")
is_eps = (outlen >= 4 && substr(outfile, outlen-3, outlen) eq ".eps")
base_fsize = font_size

if (is_png) {
    png_w = int(fig_w * png_dpi)
    png_h = int(fig_h * png_dpi)
    # pngcairo font sizes are in pixels; fontscale = dpi/72 makes the text
    # the same physical size (pt) as in the PDF/EPS output.
    set terminal pngcairo size png_w,png_h font "sans,".base_fsize fontscale png_dpi/72.0 noenhanced
} else {
    if (is_eps) {
        # vec_fontscale = 1.0 by default; some gnuplot builds draw text in
        # EPS/PDF smaller than nominal, in which case raise it (e.g. 1.5).
        set terminal epscairo size fig_w, fig_h font "sans,".base_fsize fontscale vec_fontscale noenhanced
    } else {
        set terminal pdfcairo size fig_w, fig_h font "sans,".base_fsize fontscale vec_fontscale noenhanced
    }
}
set output outfile

# --------------------------------
# Axis and style configuration
# --------------------------------
# Title, x2 axis label, x2 tick labels and top margin
# The x2 axis label and tick labels are placed by gnuplot itself (always just
# above the plot, never overlapping each other). Only the title is placed by
# hand, and the top margin is set so that the title has its own band above
# the x2 axis label:
#
#   [ pad ][ title ][ gap ][ x2 label ][ x2 tick labels ][ plot area ]
#
# All sizes below are measured in "character heights" of the terminal font,
# NOT in absolute points. gnuplot itself places the tick labels and the x2
# label in the same unit, so the layout stays consistent even if a terminal
# (e.g. epscairo) draws text larger or smaller than the nominal font_size.
# When the title is hidden (show_title=0 or empty title_text), the title band
# collapses to a small pad and the plot area gets taller.
fs   = font_size
has_title = (show_title != 0 && strlen(title_text) > 0)
tsc  = title_size * 1.0 / fs                 # title height in characters

axis_chars  = x2_band                        # x2 label + tick labels + gaps
# title band = top margin + text box (1.5 x title height) + bottom margin
title_chars = has_title ? ((title_mt + 1.5 + title_mb) * tsc) : top_pad

top_chars = axis_chars + title_chars
set tmargin top_chars
title_off = axis_chars + (title_mb + 0.75) * tsc
if (has_title) {
    # centered over the plot area; the label is vertically centered, so its
    # center lies (title_mb + 0.75 x title height) above the x2 axis band
    set label 99 title_text at graph 0.5, graph 1.0 \
        offset 0, character title_off \
        center front font "sans,".title_size
}
unset key

# Only the left (2) and top (4) borders are drawn
set border 2+4 lw 1.5
if (show_agents) {
    # the bottom border (1) is the agents axis
    set border 1+2+4 lw 1.5
}

# Horizontal axis = parallel width, placed on the top (x2 axis)
unset xtics
unset xlabel
set x2range [0 : actual_xmax]
set x2tics x_step out nomirror
set x2label xlabel_text offset 0,x2label_dy

# Second horizontal axis (bottom) = live agents, only when show_agents=1
if (show_agents) {
    # The bottom axis covers the same frame as the top axis, starting at 0.
    set xrange [0 : actual_amax]
    set bmargin x1_band
    set xtics 0, agents_step, actual_amax out nomirror textcolor rgb agents_color
    set xlabel agents_label offset 0,x1label_dy textcolor rgb agents_color
}

# Vertical axis = parallel depth, step 1 at the top (reversed)
set yrange [actual_ymax + 0.5 : 0.5]
unset ytics
set ytics ("1" 1) out nomirror
set for [i=y_step:actual_ymax:y_step] ytics add (sprintf("%d", i) i)
set ylabel ylabel_text

# Dashed vertical grid lines on the width axis
if (show_grid) {
    set grid x2tics back lw grid_lw lc rgb "black" dt grid_dt
}

set style fill solid 1.0 noborder

# --------------------------------
# End-of-execution marker and summary text in the figure
# --------------------------------
# A dashed horizontal line is drawn right below the last round so that the
# end of the execution is always visible, whether or not the depth reaches
# y_max. The summary text is placed just above it.
# (The y axis runs from 0.5 to y_max+0.5, so the line is at y = depth+0.5.)
end_y    = depth + 0.5
end_frac = (depth < actual_ymax) ? (1.0 - depth * 1.0 / actual_ymax) : 0.0

if (show_end_line) {
    set arrow 1 from graph 0, first end_y to graph 1, first end_y \
        nohead lw 2 lc rgb "black" dt 2 front
}

if (show_note) {
    # Three right-aligned lines stacked just above the end line
    # (the region at the right side is empty because bars start from the left)
    set label 1 sprintf("Total work: %d", total_work) \
        at graph 0.97, graph (end_frac + 0.135) right front
    set label 2 sprintf("Parallel depth: %d", depth) \
        at graph 0.97, graph (end_frac + 0.085) right front
    set label 3 sprintf("Terminated: %d rounds", depth) \
        at graph 0.97, graph (end_frac + 0.035) right front
}

# --------------------------------
# Plotting: one horizontal bar per step (+ agents line if show_agents=1)
#   boxxyerror columns = x : y : xlow : xhigh : ylow : yhigh
# --------------------------------
if (show_agents) {
    plot file every ::1 using col:1:(0):col:($1-bar_h/2.0):($1+bar_h/2.0) \
             axes x2y1 with boxxyerror lc rgb bar_color, \
         file every ::1 using agents_col:1 \
             axes x1y1 with lines lw agents_lw dt agents_dt lc rgb agents_color
} else {
    plot file every ::1 using col:1:(0):col:($1-bar_h/2.0):($1+bar_h/2.0) \
             axes x2y1 with boxxyerror lc rgb bar_color
}

# --------------------------------
# Console Output
# --------------------------------
print "========================================="
print " Graph plotted successfully: ", outfile
print "-----------------------------------------"
print sprintf(" Parallel depth (steps) : %d", depth)
print sprintf(" Total work (sum)       : %d", total_work)
print sprintf(" Max parallel width     : %g", width_max)
print sprintf(" Width axis range       : 0 - %g (step %g)", actual_xmax, x_step)
print sprintf(" Depth axis range       : 1 - %g (step %g)", actual_ymax, y_step)
if (show_agents) {
    print sprintf(" Peak live agents       : %g", agents_peak)
    print sprintf(" Agents axis range      : 0 - %g (step %g)", actual_amax, agents_step)
}
print sprintf(" Figure size            : %.2f x %.2f", fig_w, fig_h)
print sprintf(" Base font size         : %g", base_fsize)
print sprintf(" Title                  : %s", has_title ? "shown" : "hidden")
if (has_title) {
    print sprintf(" Title font size        : %g", title_size)
}
if (is_png) {
    print sprintf(" PNG pixel size         : %d x %d", png_w, png_h)
}
print "========================================="
set output
