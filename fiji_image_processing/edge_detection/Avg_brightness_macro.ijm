// === IMAGE STATISTICS MACRO ===
// Computes average brightness and standard deviation for each image in a folder.
// Output: Brightness_Results.csv

// Choose input folder with images
input = getDirectory("Choose a Folder with Images");

// Choose output folder for the CSV
outputDir = getDirectory("Choose a Folder to Save the CSV File");
output = outputDir + "Brightness_Results.csv";

// Clear the results table
run("Clear Results");

// Get the list of files in the input folder
list = getFileList(input);

for (i = 0; i < list.length; i++) {
    path = input + list[i];

    // Process .jpg and .png files
    if (endsWith(path, ".jpg") || endsWith(path, ".png")) {
        open(path);

        // Convert RGB image to a stack of R, G, B slices
        run("RGB Stack");

        // Create an average intensity projection across slices
        run("Z Project...", "projection=[Average Intensity]");

        // Retrieve mean brightness and standard deviation
        getStatistics(area, mean, min, max, std);

        // Store in results table
        setResult("Filename", i, list[i]);
        setResult("Avg_Brightness", i, mean);
        setResult("StdDev", i, std);

        // Close all images
        close("*");
    }
}

// Save results to CSV
saveAs("Results", output);
print("CSV saved to: " + output);
