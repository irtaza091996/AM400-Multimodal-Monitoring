// === PORE ANALYSIS MACRO ===
// Quantifies pore structure in material cross-section images.
// For each image: applies a user-defined ROI, thresholds to binary, and measures
// pore count, area percentage, average aspect ratio, and average circularity.
// Output: Pore_Analysis.csv saved to the input folder.
//
// Scale assumes 700 pixels = 1 mm. Adjust the Set Scale step if your calibration differs.

// Select input image folder
inputDir = getDirectory("Select Folder of Images");
list = getFileList(inputDir);

// Initialize output CSV
csvPath = inputDir + "Pore_Analysis.csv";
File.saveString("Filename,PoreCount,PoreArea%,AvgAspectRatio,AvgCircularity\n", csvPath);

// Step 1: Define ROI on the first image (user draws a polygon)
for (i = 0; i < list.length; i++) {
    if (endsWith(list[i], ".jpg") || endsWith(list[i], ".png") || endsWith(list[i], ".tif")) {
        open(inputDir + list[i]);
        run("Set Scale...", "distance=700 known=1 pixel=1 unit=mm");
        waitForUser("Draw ROI inside the material region, then click OK.");
        roiManager("Add");
        roiManager("Select", 0);
        roiManager("Save", inputDir + "ROI.zip");
        close();
        break;
    }
}

// Step 2: Process all images using the saved ROI
for (i = 0; i < list.length; i++) {
    if (endsWith(list[i], ".jpg") || endsWith(list[i], ".png") || endsWith(list[i], ".tif")) {
        open(inputDir + list[i]);
        run("Set Scale...", "distance=700 known=1 pixel=1 unit=mm");

        // Clear stale results
        if (isOpen("Results")) close("Results");
        if (isOpen("Summary")) close("Summary");

        // Apply saved ROI and mask outside region
        roiManager("Reset");
        roiManager("Open", inputDir + "ROI.zip");
        roiManager("Select", 0);
        run("Clear Outside");

        // Threshold to binary mask
        setAutoThreshold("Default");
        setThreshold(0, 128);
        setOption("BlackBackground", false);
        run("Convert to Mask");

        // Measure shape descriptors for each particle (pore)
        run("Set Measurements...", "area shape redirect=None decimal=3");
        run("Analyze Particles...", "size=0-Infinity circularity=0.00-1.00 display summarize add");

        // Extract pore count and area from Summary table
        poreCount = 0;
        poreAreaPercent = 0;
        if (isOpen("Summary")) {
            selectWindow("Summary");
            poreCount = Table.get("Count", 0);
            poreAreaPercent = Table.get("%Area", 0);
        }

        // Extract per-pore aspect ratio and circularity from Results table
        totalAR = 0; totalCirc = 0;
        validAR = 0; validCirc = 0;
        if (isOpen("Results")) {
            selectWindow("Results");
            n = nResults;
            for (r = 0; r < n; r++) {
                ar   = getResult("AR", r);
                circ = getResult("Circ.", r);
                if (!isNaN(ar))   { totalAR   += ar;   validAR++;   }
                if (!isNaN(circ)) { totalCirc += circ; validCirc++; }
            }
        }

        avgAR   = (validAR   > 0) ? totalAR   / validAR   : 0;
        avgCirc = (validCirc > 0) ? totalCirc / validCirc : 0;

        // Append row to CSV
        resultLine = list[i] + "," + poreCount + "," + poreAreaPercent + "," + avgAR + "," + avgCirc + "\n";
        File.append(resultLine, csvPath);

        close();
    }
}

print("Results saved to:\n" + csvPath);
