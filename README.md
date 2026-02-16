To prepare the images for analysis with this script the 
signal at the periphery of the parasite was pre-selected by manually 
tracing the outline of the parasite in Fiji (“Fiji Is Just ImageJ” 
version 1.54f) and applying the Edit > Selection > Straighten with a 
20 pixel line width to include background pixels in the data, resulting 
in a straightened images of the parasite periphery 20 pixels wide with 
the length of the periphery. The analysis script records the 3 highest 
fluorescence intensities along the width for each position along the 
periphery. The median of the 3 highest intensities was recorded as 
membrane fluorescence intensity. As the membrane was segmented to 
obtain the membrane fluorescence intensity, the intensity can be used 
without further thresholding for calculation of the 
Pearson Correlation Coefficient. (Yet a thesholded value is also
calculated).

The two channels are distinguished by containing "GFP" and "mRuby" in the
file name, respectively.
