function process_lines
% To prepare the images for analysis with this script the 
% signal at the periphery of the parasite was pre-selected by manually 
% tracing the outline of the parasite in Fiji (“Fiji Is Just ImageJ” 
% version 1.54f) and applying the Edit > Selection > Straighten with a 
% 20 pixel line width to include background pixels in the data, resulting 
% in a straightened images of the parasite periphery 20 pixels wide with 
% the length of the periphery. The analysis script records the 3 highest 
% fluorescence intensities along the width for each position along the 
% periphery. The median of the 3 highest intensities was recorded as 
% membrane fluorescence intensity. As the membrane was segmented to 
% obtain the membrane fluorescence intensity, the intensity can be used 
% without further thresholding for calculation of the 
% Pearson Correlation Coefficient. (yet a thesholded value is also
% calculated).

%the two channels are distinguished by containing "GFP" and "mRuby" in the
%file name, respectively


    % Specify your directory containing images
    imageDir = uigetdir;
    oldFolder = cd(imageDir);
    %imageDir = pwd;
    
    % Get all tif files in the directory
    %allFiles = dir(fullfile(imageDir, '*.tif'));
    allFiles = dir(fullfile('*.tif'));
    % Convert struct array to cell for easier manipulation
    fileNames = {allFiles.name};
    
    % Separate GFP and mRuby filenames
    gfpFiles = fileNames(contains(fileNames, 'GFP'));
    mRubyFiles = fileNames(contains(fileNames, 'mRuby'));
    
    % Function to extract image number from filename
    % Assumes pattern like: ...ImageX...
    extractNumber = @(fname) str2double(regexp(fname, 'Image(\d+)', 'tokens', 'once'));
    
    % Extract numbers
    gfpNums = cellfun(extractNumber, gfpFiles);
    mRubyNums = cellfun(extractNumber, mRubyFiles);
    
    % Sort based on image number
    [gfpNums, gfpIdx] = sort(gfpNums);
    [mRubyNums, mRubyIdx] = sort(mRubyNums);
    
    gfpFiles = gfpFiles(gfpIdx);
    mRubyFiles = mRubyFiles(mRubyIdx);
    
    % Check that both channels have the same set of image numbers
    if ~isequal(gfpNums, mRubyNums)
        error('Mismatch in image numbers between GFP and mRuby files.');
    end
    
    % Now, load the images into a cell array
    numImages = length(gfpFiles);
    allImages = cell(numImages, 2);  % Column 1: GFP, Column 2: mRuby
    
    for i = 1:numImages
        gfpImgPath = fullfile(imageDir, gfpFiles{i});
        mRubyImgPath = fullfile(imageDir, mRubyFiles{i});
        
        % Read images (assuming they are 2D single-plane images)
        gfpImg = imread(gfpImgPath);
        mRubyImg = imread(mRubyImgPath);
        
        % Store in cell array
        allImages{i,1} = gfpImg;
        allImages{i,2} = mRubyImg;
    end
    
    % allImages is now a cell array with:
    % - allImages{i,1} = GFP image #i
    % - allImages{i,2} = mRuby image #i
    
    % Optionally, you can confirm the loading:
    disp(['Loaded ', num2str(numImages), ' pairs of images.']);
    
    
    
    numImages = size(allImages, 1);
    results = cell(numImages, 2); % Column 1 for GFP, Column 2 for mRuby
    
    for i = 1:numImages
        gfpImg = allImages{i,1};
        mRubyImg = allImages{i,2};
        
        % Ensure the images are numeric arrays
        % (They should be from imread, but if needed):
        % gfpImg = double(gfpImg);
        % mRubyImg = double(mRubyImg);
        
        % Find top 3 values along dimension 2 (columns) for each row
        top3_gfp = maxk(gfpImg, 3, 1);    % For each row in gfpImg, top 3 values as Mx3
        top3_mRuby = maxk(mRubyImg, 3, 1);
        
        % Now average all these top-3 values
        % avg_gfp = mean(top3_gfp, 1);      
        % avg_mRuby = mean(top3_mRuby, 1);
        avg_gfp = median(top3_gfp, 1);      
        avg_mRuby = median(top3_mRuby, 1);
        % Store results
        results{i,1} = avg_gfp;
        results{i,2} = avg_mRuby;
    

        
        R = corrcoef(avg_gfp, avg_mRuby);
    
        % Extract the Pearson correlation coefficient from the off-diagonal element
        pearson_correlation(i) = R(1,2);
        
        %Thresholding
        lvls = 2;
        [thresh1, metric1] = multithresh(avg_gfp,lvls);
        [thresh2, metric2] = multithresh(avg_mRuby,lvls);
        idx1 = find(avg_gfp>thresh1(1));
        idx2 = find(avg_mRuby>thresh2(1));
        mask = zeros(size(avg_gfp));
        mask(idx1) = 1;
        mask(idx2) = 1;
        
        figure(1); 
        clf; 
        hold on;
        plot(avg_gfp/max(avg_gfp));
        plot(avg_mRuby/max(avg_mRuby));
        plot(mask);
        hold off;
        Cidx = find(mask==1);
        RThreshold = corrcoef(avg_gfp(Cidx), avg_mRuby(Cidx));
        pearson_correlationT(i) = RThreshold(1,2);
        % %with nomalization
        % N_avg_gfp = avg_gfp/max(avg_gfp);
        % N_avg_mRuby = avg_mRuby/max(avg_mRuby);
        % 
        % figure(2); 
        % clf; 
        % hold on;
        % plot(N_avg_gfp);
        % plot(N_avg_mRuby);
        % hold off;
        % 
        % R = corrcoef(N_avg_gfp, N_avg_mRuby);
        % 
        % % Extract the Pearson correlation coefficient from the off-diagonal element
        % N_pearson_correlation = R(1,2)
    
    end
    
    % 'results' now contains the average of the top 3 values along dimension 2
    % for each image pair:
    % results(i,1) = average top-3 (dim-2) value for GFP channel of image pair i
    % results(i,2) = average top-3 (dim-2) value for mRuby channel of image pair i
    
    
    % Define the output Excel file name
    excelFileName = 'analysis_results.xlsx';
    
    corrData = cell(size(gfpFiles,2)+1,5); 
    corrData(1,:) = {"Filename", "ImageNumber", "Channel", "Pearson","Pearson after Threshold"};
    for i = 1:length(gfpFiles)
        corrData{i+1,1} = gfpFiles{i};
        corrData{i+1,2} = gfpNums(i);
        corrData{i+1,3} = "GFP-mRuby";
        corrData{i+1,4} =  pearson_correlation(i);
        corrData{i+1,5} =  pearson_correlationT(i);
    end
    
    % Write to sheet 1
    writecell(corrData, excelFileName, 'Sheet', 'Pearsons coeff');
    
    gfpData = cell(length(gfpFiles)+1,4);
    gfpData(1,:) = {"Filename", "ImageNumber", "Channel", "AvgGFP"};
    for i = 1:length(gfpFiles)
        gfpData{i+1,1} = gfpFiles{i};
        gfpData{i+1,2} = gfpNums(i);
        gfpData{i+1,3} = "GFP";
        lineData = results{i,1};
        for k=1:length(lineData)
            gfpData{i+1,k+3} = lineData(k);
        end
    end
    
    % Write to sheet 2
    writecell(gfpData, excelFileName, 'Sheet', 'channel 1');
    
    mRubyData = cell(length(mRubyFiles)+1,4);
    mRubyData(1,:) = {"Filename", "ImageNumber", "Channel", "AvgmRuby"};
    for i = 1:length(mRubyFiles)
        mRubyData{i+1,1} = mRubyFiles{i};
        mRubyData{i+1,2} = mRubyNums(i);
        mRubyData{i+1,3} = "mRuby";
        lineData = results{i,2};
        for k=1:length(lineData)
            mRubyData{i+1,k+3} = lineData(k);
        end
        %mRubyData{i+1,4} = results(i,2);
    end
    
    % Write to sheet 3
    writecell(mRubyData, excelFileName, 'Sheet', 'channel 2');
    
    cd(oldFolder);
end