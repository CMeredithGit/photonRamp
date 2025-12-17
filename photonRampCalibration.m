function [result] = photonRampCalibration(Data,gainFactor,wavelengths,spotSize,showPlot)
%PHOTONRAMPCALIBRATION ENTER SHORT DESCRIPTION HERE
% ENTER ANALYSIS DESCRIPTIONS HERE
%
% ----------------------------------------------------------------------- %
% README!!!
% ---------- %
% This template has a special syntax for Iris.
%
% It is always best to put some sort of description in the header of
% the analysis function so that you, and/or others, can understand the
% purpose of the function as well as all the arguments (input and output).
% It is also very good practice to keep a log of changes and notes related
% to the function's purpose up here.
%
% First, we must have Data as the first argument to the function. This
% argument will be of class IrisData, the file should be on your MATLAB
% path so you can use it while Iris is running or later in your MATLAB session.
% This object has a few convenience methods builtin that help you perform
% common tasks such as averaging groups of Datums. For a detailed
% description of the included methods, see doc('IrisData').
%
% Next, any input can have, but doesn't require, a default value which
% we can set in a special syntax, shown below. Briefly, using the block
% comment tags %{...%}, and the definition sign, a colon followed by an
% equals sign, we can set default values. 
%
% It is important that 1) argument default names are case-sensitive and
% MUST match the argument name in the function definition line and 2) must
% be valid MATLAB expressions, that is, if you need it to be a char vector,
% then you must wrap the text in double quotes. Note that spaces are
% ignored so separate array elements with commas, and each definition 
% MUST ONLY BE ONE LINE. The parser will ignore
% any line breaks and using the MATLAB newline syntax, ..., will break the
% parser.
%
% --- SET YOUR DEFAULTS BELOW --- %
%{
DEFAULTS
Data:=DataObject
gainFactor:=100
wavelengths:=[-1]
spotSize:=2.82e7
showPlot:=0
%}
%
% ----------------------------------------------------------------------- %

%% Begin Analysis
% Use the Data object, see doc('IrisData')

% Filter the data and split by the label
D = Data.Filter('type', 'lowpass',...
    'freq', 80).Split('groupBy','label');

labelArray = NaN(length(D),1);

for idx = 1:length(D)
    dataMat = D{idx,1}.getDataMatrix;
    x = mean(dataMat.x{1},2) -1;
    y = mean(dataMat.y{1},2) .* -1 .* gainFactor;
    label = D{idx,1}.Specs.Table.Label{1};
    lambda = str2double(label(1:3));
    label = strrep(label,'_', ' ');

    photons = calPhotons(lambda,x,y,spotSize);
    calData(idx) = photons;
    labelArray(idx) = string(label);

    %disp(label);
    %disp(y(end));
    
    if showPlot == 1
        figure; 
        line(photons.stimVoltage,photons.photonDensity);
        title(label);
    else
    end
end

for idx = 1:length(labelArray)
    calData(idx).label = labelArray(idx);
end

result = calData;



end % End of analysis
