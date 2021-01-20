clear
clc

dTraining = dir(fullfile(fileparts(mfilename('fullpath')), '..', 'data', 'training', '*h*'); % declare directory
subDirListTraining = fullfile({dTraining.folder}', {dTraining.name}'); % create a sub-directory list
subDirListTraining(~[dTraining.isdir]) = []; %remove non-directories

dTesting = dir(fullfile(fileparts(mfilename('fullpath')), '..', 'data', 'testing', '*h*'); % declare directory
subDirListTesting = fullfile({dTesting.folder}', {dTesting.name}'); % create a sub-directory list
subDirListTesting(~[dTesting.isdir]) = []; %remove non-directories

%********************************************************************************
%*********************************** Training ***********************************
%********************************************************************************

yTraining = cell(13,7);     % declare a cell array to read audio in it, 13 folders x 7 files
ftTraining = cell(13,7);    % declare a cell array to calculate fourier transform in it , 13 folders x 7 files
%loop through folders
for i = 1:length(subDirListTraining)
    fileListTraining= dir(fullfile(subDirListTraining{i}, '*.wav'));
    % Loop through files
    for j = 1:size(fileListTraining,1)
        [yTraining{i,j},fs] = audioread(fullfile(fileListTraining(j).folder, fileListTraining(j).name));
        yTraining{i,j} = abs(fft(yTraining{i,j},2048));
        yTraining{i,j} = yTraining{i,j}(1:1024);
        yTraining{i,j} = LPF(yTraining{i,j},fs);
        [yTraining{i,j},ftTraining{i,j}] = findpeaks(yTraining{i,j}, 'NPeaks', 2);
        % best accuracy is 28% @ filter order 17, stopband Frequency 500
    end
end
% reading audio process has end

%********************************************************************************
%*********************************** Testing ************************************
%********************************************************************************

yTesting = cell(13,3);      % declare a cell array to read audio in it, 13 folders x 3 files
ftTesting = cell(13,3);    % declare a cell array to calculate fourier transform in it , 13 folders x 3 files
%loop through folders
for i = 1:length(subDirListTesting)
    fileListTesting= dir(fullfile(subDirListTesting{i}, '*.wav'));
    % Loop through files
    for j = 1:size(fileListTesting,1)
        [yTesting{i,j},fs] = audioread(fullfile(fileListTesting(j).folder, fileListTesting(j).name));
        yTesting{i,j} = abs(fft(yTesting{i,j},2048));
        yTesting{i,j} = yTesting{i,j}(1:1024);
        yTesting{i,j} = LPF(yTesting{i,j},fs);
        [yTesting{i,j},ftTesting{i,j}] = findpeaks(yTesting{i,j}, 'NPeaks', 2);
    end
end
% reading audio process has end

c = 0; % this is just a counter
DTesting = cell(13,7); % cell array to put result of distance in it, for each file of testing i will calculate the distance with all training files which are 13 different sounds, each sound has 7 values 
result = cell(13,39);
%calculate distances
for i = 1:length(ftTesting)%length return 13
    % Loop through files
    for j = 1:width(ftTesting)%width return 3
        Fcurrentfile = ftTesting{i,j};
        for k = 1:length(DTesting)%length return 13
            for l = 1:width(DTesting)%width return 7
                DTesting{k,l} = sqrt((Fcurrentfile(1)-ftTraining{k,l}(1))^2 + (Fcurrentfile(2)-ftTraining{k,l}(2))^2);
            end
        end
        D_min_testing = min(cell2mat(DTesting),[], 2);

        c = c + 1;
        for m = 1:13
            result{m,c} = D_min_testing(m);
        end   
    end
end

res = cell2mat(result);
[val,loc] = min(res,[],1);

% evaluate the hit and mis in our system
hit=0;
mis=0;
count=0;
for i=1:13  
    for j=1:3 
        count = count + 1;
        if (loc(count) == i)
            hit = hit + 1;
        else
            mis = mis + 1;
        end
        
    end
end

hitRate = hit/39;

%********************************************************************************
%the code below is for testing files from doctor which are in the same directory
%********************************************************************************

yFinalTesting = cell(1,26);     %declare a cell array to read audio in it, 26 files
ftFinalTesting = cell(1,26);
fileListFinalTesting = dir(fullfile(fileparts(mfilename('fullpath')), '..', 'data', 'FinalTesting', '*.wav');
% Loop through files
for i = 1:size(fileListFinalTesting,1)
    yFinalTesting{1,i} = audioread(fullfile(fileListFinalTesting(i).folder, fileListFinalTesting(i).name));
    yFinalTesting{1,i} = abs(fft(yFinalTesting{1,i},2048));
    yFinalTesting{1,i} = yFinalTesting{1,i}(1:1024);
    yFinalTesting{1,i} = LPF(yFinalTesting{1,i},fs);
    [yFinalTesting{1,i},ftFinalTesting{1,i}] = findpeaks(yFinalTesting{1,i}, 'NPeaks', 2);
end

c = 0; % this is just a counter
RFinalTesting = cell(13,7);
resultFinalTesting = cell(13,39);
%calculate distances
for i = 1:length(ftFinalTesting) %length return 26
    currentfile = ftFinalTesting{i};
    for k = 1:length(RFinalTesting)%length return 13
        for l = 1:width(RFinalTesting)%width return 7
            RFinalTesting{k,l} = sqrt((currentfile(1)-ftTraining{k,l}(1)).^2 + (currentfile(2)-ftTraining{k,l}(2)).^2);
        end
    end
    R_min_FinalTesting = min(cell2mat(RFinalTesting),[], 2);

    c = c + 1;
    for m = 1:13
        resultFinalTesting{m,c} = R_min_FinalTesting(m);
    end
end

Finalres = cell2mat(resultFinalTesting);
[value,location] = min(Finalres,[],1);

% print result in terminal
for i=1:26 
   
   switch(location(i))
   case 1
      fprintf('had\n');
   case 2 
      fprintf('hade\n');
   case 3
      fprintf('hard\n');
   case 4
      fprintf('head\n');
   case 5
      fprintf('heard\n');
   case 6 
      fprintf('heed\n');
   case 7
      fprintf('hid\n');
   case 8 
      fprintf('hide\n');
   case 9 
      fprintf('hoard\n');
   case 10 
      fprintf('hod\n');
   case 11 
      fprintf('hood\n');
   case 12 
      fprintf('hudd\n');
   case 13 
      fprintf('whod\n');
   otherwise
      fprintf('Invalid word\n' );
   end

end