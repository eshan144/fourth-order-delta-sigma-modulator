clear;
clc;
close all;

run('parameters.m');

results = [];  

for order = orders

    if order==3
        optModes = [0 1 2];
    else
        optModes = [0 1];
    end

    for OSR = OSRs

        fs = 2*BW*OSR;

        for opt = optModes

            fprintf('\n');
            fprintf('Order=%d  OSR=%d  Opt=%d\n',order,OSR,opt);

            try

                ntf = synthesizeNTF(order,OSR,opt,Hinf);

                [sqnr,amp] = predictSNR(ntf,OSR);

                [peakSQNR,idx] = max(sqnr);

                peakAmp = amp(idx);

                results = [results;
                    order ...
                    OSR ...
                    opt ...
                    fs ...
                    peakSQNR ...
                    peakAmp];

            catch

                fprintf('Failed\n');

            end

        end

    end

end

T = array2table(results,...
'VariableNames',...
{'Order',...
'OSR',...
'OptMode',...
'fs_Hz',...
'PeakSQNR_dB',...
'PeakAmplitude'});

T = sortrows(T,'PeakSQNR_dB','descend');

disp(T)

disp('Target Achieved')

disp(T(T.PeakSQNR_dB>=targetSQNR,:))