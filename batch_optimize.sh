#!/bin/bash

# === Multi-Format Scientific Figure Converter & Optimizer ===
# Run this from the project root (figure_optimizer/)

INPUT_DIR="./input"
OUTPUT_DIR="./output"
DIFF_DIR="./diffs"
TEX_DIR="./tex_output"
LOG_FILE="$TEX_DIR/metadata.csv"

mkdir -p "$OUTPUT_DIR" "$DIFF_DIR" "$TEX_DIR"

echo "filename,original_size_kb,optimized_size_kb,resolution,format" > "$LOG_FILE"

echo "🔄 Starting batch image optimization..."

shopt -s nullglob
for img in "$INPUT_DIR"/*; do
    # if the directory was empty, the loop won't run thanks to nullglob
    filename=$(basename "$img")
    name="${filename%.*}"
    ext="${filename##*.}"
    ext_lc=$(echo "$ext" | tr '[:upper:]' '[:lower:]')
    echo "📸 Processing: $filename"

    case "$ext_lc" in
        jpg|jpeg|png)
            magick "$img" -strip -resize 1000x1000\> -quality 85 -gravity SouthEast -pointsize 20 -annotate +10+10 "Optimized Figure" "$OUTPUT_DIR/$name.png"
            outfile="$OUTPUT_DIR/$name.png"
            ;;
        svg)
            inkscape "$img" --export-type=png --export-filename="$OUTPUT_DIR/$name.png"
            magick "$OUTPUT_DIR/$name.png" -gravity SouthEast -pointsize 20 -annotate +10+10 "Optimized Figure" "$OUTPUT_DIR/$name.png"
            outfile="$OUTPUT_DIR/$name.png"
            ;;
        eps)
            epstopdf "$img" --outfile="$OUTPUT_DIR/$name.pdf"
            outfile="$OUTPUT_DIR/$name.pdf"
            ;;
        *)
            echo "⚠️  Skipping unsupported format: $filename"
            continue
            ;;
    esac

    # Record metadata only if output file exists
    if [ -f "$outfile" ]; then
        orig_size=$(du -k "$img" | cut -f1)
        opt_size=$(du -k "$outfile" | cut -f1)
        # only identify raster outputs (pdf identify may differ)
        res=$(magick identify -format "%wx%h" "$outfile" 2>/dev/null || echo "N/A")
        format=$(magick identify -format "%m" "$outfile" 2>/dev/null || echo "N/A")
        echo "$filename,$orig_size,$opt_size,$res,$format" >> "$LOG_FILE"
    fi
done
shopt -u nullglob

echo "✅ Optimization complete! Results saved in $OUTPUT_DIR"
echo "🧾 Metadata logged in $LOG_FILE"

