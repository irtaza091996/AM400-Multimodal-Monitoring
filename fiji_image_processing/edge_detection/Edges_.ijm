// === EDGE DETECTION BATCH MACRO ===

// Input folder
input = getDirectory("Choose a folder with images");

// Output folder
output = getDirectory("Choose a folder to save the edge detected images");

// Get list of files
list = getFileList(input);

for (i = 0; i < list.length; i++) {
    path = input + list[i];

    // Process .jpg, .png, and .tif files
    if (endsWith(path, ".jpg") || endsWith(path, ".png") || endsWith(path, ".tif")) {
        open(path);

        // Apply edge detection
        run("Find Edges");

        // Save processed image as JPEG to the selected output folder
        saveAs("Jpeg", output + list[i]);

        // Close current image
        close();
    }
}

print("Edge-detected files saved to: " + output);
