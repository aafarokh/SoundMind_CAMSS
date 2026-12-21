clearvars
tic
Fs = 5000;
Ts = 1/Fs;
%%subject number:
% subject = 'SM217';
% sn = 34;
subject_vector = {'SM200','SM201','SM202','SM203','SM204','SM205','SM206','SM207','SM208','SM209','SM210',...
    'SM211','SM212','SM213','SM214','SM215','SM217','SM218','SM219','SM220',...
    'SM221','SM222','SM223','SM224','SM225','SM226','SM227','SM228','SM229','SM230',...
    'SM231','SM232','SM233','SM234'}; 

%experiment settings
number_of_sounds = 13;
number_of_trials = 5;
number_of_subjects = length(subject_vector);
number_of_channels = 64;

powers_matrix = zeros(number_of_subjects,number_of_sounds);

for sn = 1:number_of_subjects % 14 %[1:13,15:22,24:25,27:34] %exclude 14, 23 , 26 for now, until fix it
    subject = subject_vector{sn};
    disp(subject)
    %Filepath
    filepath = ['/Users/amirali/Desktop/brainstorm_db/Healthy_55_75/data/',subject,'/'];
    filepath_save = ['/Users/amirali/Desktop/UCC Work/55-75_Healthy/',subject,'/'];
    if ~exist([filepath_save,'Results'],'dir') %check if a folder exist to save the results
        mkdir([filepath_save,'Results'])
    end
    savepath = [filepath_save,'Results/'];
    % savepath2 = ['/Users/amirali/Desktop/UCC Work/55-75_Healthy_FrequencyOptimisation_June/',subject,'/FFR Results/'];
    savepath3 = '/Users/amirali/Desktop/UCC Work/55-75_Healthy/All/';
    % savepath4 = ['/Users/amirali/Desktop/UCC Work/55-75_Healthy_FrequencyOptimisation_June/','All','/FFR Results/'];

    %Filepath for stimuli (sounds)
    stimfilepath = '/Users/amirali/Desktop/UCC Work/55-75_Healthy_FrequencyOptimisation/Phase 1.3 gamma tuning and stim refining/';

    %channels info and identifying good eeg channels
    bad_channels = [];
    k=1;
    for j=1:number_of_trials %go through all 5 trails and find bad channels for each
        load([filepath,subject,'_sounds',num2str(j),'_bl_band_notch/channel.mat'])
        load([filepath,subject,'_sounds',num2str(j),'_bl_band_notch/data_S__',num2str(k),'_trial001','.mat'])
        bad_channels_j = find(ChannelFlag==-1);
        bad_channels = [bad_channels;bad_channels_j];
    end
    bad_channels = unique(bad_channels); %remove repetetive channels over different trials
    all_channels = 1:64;
    no_eeg_channels = [2,3,62,63,64]; %no eeg channels
    all_channels(no_eeg_channels) = 0; %remove no eeg channels
    all_channels(bad_channels) = 0; %remove bad channels

    good_channels = all_channels(all_channels~=0);

    %load S, stimulations and creat the good segments of the EEG
    for k=1:number_of_sounds
        F_appended{k} = [];
        for j=1:number_of_trials
            if sn == 14 && k == 3 && j==3 %because S3 does not exist for SM213 during the 3rd trial
                F_all{k,j} = [];
            elseif sn == 23 && k == 10 && j==3%because S10 does not exist for SM223 during the 3rd trial
                F_all{k,j} = [];
            elseif sn == 26 && k == 5 && j==4 %because S5 does not exist for SM226 during the 4th trial
                F_all{k,j} = [];
            else
                if k<10
                    load([filepath,subject,'_sounds',num2str(j),'_bl_band_notch/data_S__',num2str(k),'_trial001','.mat'])
                elseif k>=10
                    load([filepath,subject,'_sounds',num2str(j),'_bl_band_notch/data_S_',num2str(k),'_trial001','.mat'])
                end
                % F_all{k,j} = F(:,1:1*Fs); %choose exact one second of the data (just to be sure)
                F_all{k,j} = F;
                %append all trials together for every stimulus for continuous
                %analysis:
                F_appended{k} = [F_appended{k},F_all{k,j}];
            end
        end

        % if k<=number_of_sounds
        % [xs,sratex] = audioread([stimfilepath,'S',num2str(k),'.wav']);
        % end

        if ~isempty(Events)
            xs = []; sratex = 1;
            [F_clean, S_clean, val]= remove_bad(F_appended{k},Events,Fs,xs', sratex);
            F_good_segments{k} = F_clean;
            % S_good_segments{1,k} = S_clean;
            valid{1,k} = val;
        end
        % F_good_segments{k} = F_appended{k};
    end

    % %compute PSDs
    % color_all = 'm'; color_mean = 'k'; xlimit = [0 200]; ylimit = [0 0.1];
    % % ylimit = [10^-4 10^-1];
    % [pp, f0] = psd_estimate(filepath,F_good_segments{1,k},Fs,k,ChannelVector,color_all,xlimit,ylimit);
    % px = pp(:,ChannelVector,:);
    % p1 = squeeze(mean(px,2));
    % for j=1:5
    %     plot(f0,p1(j,:), 'Color',color_mean)
    % end
    % % set(gca, 'YScale', 'log')
    % ylabel('PSD (\muV^2/Hz)')
    % xlabel('Frequency (Hz)')
    %
    % powers{k} = p1; %save the PSDs

    %load baseline (resting state @ pre stimulation)
    k=number_of_sounds+1;
    j=1;
    load([filepath,subject,'_rest1_bl_band_notch/data_block001.mat'])
    if ~isempty(Events)
        [F_clean, S_clean, val]= remove_bad(F,Events,Fs,xs', sratex);
        F_good_segments{1,k} = F_clean;
        % valid{1,k} = val;
    end
    F_all{k,j} = F_clean;

    % %compute PSDs
    % color_all = 'c'; color_mean = 'b'; xlimit = [0 200]; ylimit = [0 0.1];
    % % ylimit = [10^-4 10^-1];
    % [pp, f0] = psd_estimate(filepath,F_good_segments{1,k},Fs,k,ChannelVector,color_all,xlimit,ylimit);
    % px = pp(:,ChannelVector,:);
    % p1 = squeeze(mean(px,2));
    %
    % plot(f0,p1,'LineWidth',1, 'Color',color_mean)
    %
    % % set(gca, 'YScale', 'log')
    % ylabel('PSD (\muV^2/Hz)')
    % xlabel('Frequency (Hz)')
    %
    % powers{k} = p1; %save the PSDs


    % %load baseline (resting state @ post stimulation)
    % k=number_of_pilot_sounds+2;
    %     load([filepath,'rest2_bl_band_notch/data_block001.mat'])
    % j=1;
    % F_all{k,j} = F;

    % if ~isempty(Events)
    %     [F_clean, S_clean, val]= remove_bad(F,Events,Fs,xs', sratex);
    %     F_good_segments{1,k} = F_clean;
    %     % valid{1,k} = val;
    % end

    % %compute PSDs
    % color_all = 'c'; color_mean = 'b'; xlimit = [0 200]; ylimit = [0 0.1];
    % % ylimit = [10^-4 10^-1];
    % [pp, f0] = psd_estimate(filepath,F_good_segments{1,k},Fs,k,ChannelVector,color_all,xlimit,ylimit);
    % px = pp(:,ChannelVector,:);
    % p1 = squeeze(mean(px,2));
    %
    % plot(f0,p1,'LineWidth',1, 'Color',color_mean)
    %
    % % set(gca, 'YScale', 'log')
    % ylabel('PSD (\muV^2/Hz)')
    % xlabel('Frequency (Hz)')
    %
    % powers{k} = p1; %save the PSDs

    % F_good_segments(cellfun(@isempty,F_good_segments)) = {NaN}; %convert empty elements of the cell to NaNs for later

    % Epoching and frequency following response (FFR)
    %% Epoching method

    fc_low = 30; %highpass filter cut off frequency
    fc_high = 100;
    % [b,a] = butter(5, [fc_low, fc_high]/(Fs/2), 'bandpass'); %bandpass filter deing
    [b,a] = butter(5, fc_low/(Fs/2), 'high'); %bandpass filter desing
    for k =1:number_of_sounds
        % for j=1:number_of_trials
        F_all_filt{k} = filtfilt(b, a, F_good_segments{k}');
        F_all_filt{k} = F_all_filt{k}';
        % end
    end
    % for k =number_of_pilot_sounds+1
    %     for j=1
    %         F_all_filt{k,j} = filtfilt(b, a, F_all{k,j}');
    %         F_all_filt{k,j} = F_all_filt{k,j}';
    %     end
    % end

    % F_all_filt = F_all; %no filtering

    % k = 1; %sound number
    % load([filepath, subject, '_sounds_bl_band_notch/data_S__',num2str(k),'_trial001.mat'])
    % window = 1*Fs; % 500 milisecond window or one second


    % epoch_num = round(length(F_all_filt{k})/window);
    % % epoch_vector = [1:floor(Events(3).times(1,1)),ceil(Events(3).times(2,1)):floor(Events(3).times(1,2))];
    % epoch_num = number_of_trials;
    % for epoch = 1:epoch_num
    %     % n = epoch - 1;
    %     F_all_epoched(:,:,epoch) = F_all_filt{k,epoch};
    %     % valid_all(:,epoch) = valid{k}((n*window)+1:(n+1)*window);
    % end
    % % good_epochs = all(valid_all);
    % % F_all_epoched = F_all_epoched(:,:,good_epochs);

    % F_all_epoched_mean = mean(F_all_epoched,3);
    % epoched_signals_rms = rms(F_all_epoched_mean');

    % ch = 1; %plot for a particular channel
    % figure;
    % plot(F_all_epoched_mean(ch,:));
    % hold on
    % plot(epoched_signals_rms(ch)*ones(size(F_all_epoched_mean,2)))
    % % get the spectra:
    % [p0,f0]=pwelch(F_all_epoched_mean(ch,:),Fs,Fs/2,[],Fs);
    % figure;
    % plot(f0, p0); zoom xon
    %
    % fq = f0(1):0.2:f0(end);
    % pq =interp1(f0,p0,fq);
    % figure; plot(f0,p0,'o',fq,pq,':.'); zoom xon
    %
    % %ERP image for the particular sound and channel
    % ERP_ch = squeeze(F_all_epoched(ch,:,:))';
    % figure;
    % imagesc(ERP_ch)

    F_all_rest = F_all{14}(:, 10*5000:11*5000-1);
    power = zeros(64,number_of_sounds);
    window = 1*Fs; %1 second window of the epoch
    %repeat for all sounds
    stimfreq = 42;
    % for stimfreq=37:1:45
    for k = 1:number_of_sounds %sound number
        % if sn==14 && k==3 %because S3 does not exist for SM213 during the 3rd trial
        %     break
        % end
        % if sn==23 && k==10 %because S10 does not exist for SM223 during the 3rd trial
        %     break
        % end
        % if sn==26 && k==5 %because S5 does not exist for SM226 during the 4th trial
        %     break
        % end
        epoch_num = round(length(F_all_filt{k})/window);
        F_all_epoched = zeros(64,5000,epoch_num);
        valid_all = zeros(5000,epoch_num);
        for epoch = 1:epoch_num
            n = epoch - 1;
            if (n+1)*window<length(F_all_filt{k})
                F_all_epoched(:,:,epoch) = F_all_filt{k}(:,(n*window)+1:(n+1)*window);
                valid_all(:,epoch) = valid{k}((n*window)+1:(n+1)*window);
            end
        end
        good_epochs = all(valid_all);
        F_all_epoched = F_all_epoched(:,:,good_epochs);

        F_all_epoched_mean = mean(F_all_epoched,3);

        if isnan(F_all_epoched_mean)
            continue
        end

        for i=good_channels
            % F_all_epoched_mean(i,:) = (F_all_epoched_mean(i,:)-mean(F_all_epoched_mean(i,:)))/std(F_all_epoched_mean(i,:));
            
            % %%For the envelope analysis uncomment below
            % [sound_env, sslv] = envelope(F_all_epoched_mean(i,:));
            % [rest_env, sslrv] = envelope(F_all_rest(i,:));
            % mu(i) = mean(sound_env);
            % stdp(i) = std(sound_env);
            % 
            % mur(i) = mean(rest_env);
            % stdr(i) = std(rest_env);
            % %%%

            mu(i) = mean(F_all_epoched_mean(i,:));
            stdp(i) = std(F_all_epoched_mean(i,:));

            mur(i) = mean(F_all_rest(i,:));
            stdr(i) = std(F_all_rest(i,:));
        end

        for i=good_channels
            signal_sound = (F_all_epoched_mean(i,:)-mu(i))/stdp(i);
            signal_rest = (F_all_rest(i,:)-mur(i))/stdr(i);
            % [signal_sound, ssl] = envelope((F_all_epoched_mean(i,:)-mu(i))/stdp(i));
            % [signal_rest, sslr] = envelope((F_all_rest(i,:)-mur(i))/stdr(i));
            [p0,f0]=pwelch(signal_sound,Fs,Fs/2,[],Fs);
            [pr,fr]=pwelch(signal_rest,Fs,Fs/2,[],Fs); %the power at the baseline (pre) for one second
            p0 = 10*log10(p0./pr); %subtract the baseline power
            % p0 = 10*log10(p0); %convert units to dB
            fq = f0(1):0.2:f0(end); %interpolate the data becuase there is not enough points in the spectral space
            pq =interp1(f0,p0,fq);
            p_ind = find_ind(fq, stimfreq);
            power(i,k) = pq(p_ind);
        end
    end
    power_good_channels = power(good_channels,:);
    power = [power(1,:);power(4:61,:)]; % for the sake of diagram, keeps the bad channels with zero power
    power_mean = mean(power_good_channels(:,:),1);
    h=figure('Position', [700 100 700 700]);
    load colormap2.mat
    ax1 = subplot(10,1,[1 9]);
    imagesc(power(:,:))

    % if x==1
    %     title(['Modulation of EEG signals envelope around ', num2str(central_freq), ' Hz']); hold on
    % else
    %     title(['Modulation of EEG signals around ', num2str(central_freq), ' Hz']); hold on
    % end
    colorbar
    colormap(cmap)

    xticks([1:number_of_sounds])
    xticklabels({'S1','S2','S3','S4','S5','S6','S7','S8','S9','S10','S11','S12','S13'})
    % xtickangle(45)

    % chanName = cell(1,size(F,1)-5);
    for x = [1,4:size(power,1)+3]
        % for x = 1:size(F,1)
        chanName{x} = Channel(x).Name;
    end
    % chanName = chanName(~cellfun('isempty',chanName));
    % yticks([1:size(F,1)-5]);
    yticks([1:x]);
    yticklabels({chanName{1},chanName{4:x}})

    for m = 0.5:64
        xh = linspace(0,number_of_sounds+.5);
        yh = m*ones(length(xh));
        line(xh,yh, 'Color', 'k')
    end
    for n = 0.5:number_of_sounds+.5
        yv = linspace(0,number_of_channels+.5);
        xv = n*ones(length(yv));
        line(xv,yv, 'Color', 'k')
    end
    colorbar
    title(['PSD values at ',num2str(stimfreq),' Hz for ',subject]); hold on

    %mark bad channels as red label on the y axis
    if ~isempty(bad_channels)
        ticklabels = get(gca,'YTickLabel');
        for i = bad_channels'
            if i==1
                ticklabels{i} = ['\color{red} ' ticklabels{i}];
            else
                ticklabels{i-2} = ['\color{red} ' ticklabels{i-2}];
            end
        end
        % set the tick labels
        set(gca, 'YTickLabel', ticklabels);
    end

    ax2 = subplot(10,1,10);
    imagesc(power_mean)
    colormap(cmap)
    xticks([1:number_of_sounds])
    % xticklabels({'37','38','39','40','41','42','43','44','45'})
    hold on
    c = colorbar;
    % c.Limits = [0 .02];
    for n = 0.5:number_of_sounds+.5
        yv = linspace(0,2);
        xv = n*ones(length(yv));
        line(xv,yv, 'Color', 'k')
    end
    % save(['entrainment_',subject,'.mat'], 'z_mean','-mat')
    set(gca, 'XTickLabel', [], 'YTickLabel', [])

    drawnow
    saveas(h,[savepath,'Checker_FFR_',subject,'_S1_to_S13_at',num2str(stimfreq),'Hz.jpg']);
    saveas(h,[savepath,'Checker_FFR_',subject,'_S1_to_S13_at',num2str(stimfreq),'Hz.svg']);
    saveas(h,[savepath,'Checker_FFR_',subject,'_S1_to_S13_at',num2str(stimfreq),'Hz.fig']);
    close
    powers_matrix(sn,:) =  power_mean;

    %write power values in an excel file
    writematrix(power,[savepath,'P_max_Checkers_S1-S13_',num2str(subject),'.csv'])
    writematrix(powers_Imatrix,[savepath3,'P_max_Checkers_S1-S13_All.xls'],'Range','A2')
    writecell({'S1','S2','S3','S4','S5','S6','S7','S8','S9','S10','S11','S12','S13'},...
        [savepath3,'P_max_Checkers_S1-S13_All.xls'],'Range','A1:M1')

    % end
    % hfx = figure;
    % imagesc(powers_matrix)
    % yticks([1:9])
    % yticklabels({'37','38','39','40','41','42','43','44','45'})
    % colormap(cmap)
    % grid off
    % xticks(1:number_of_pilot_sounds)
    % xlabel("S")
    % ylabel('Frequency (Hz)')
    % colorbar
    % saveas(hfx,[savepath2,'Power_max_Checkers_S1-S9',num2str(subject),'.jpg']);
    % saveas(hfx,[savepath2,'Power_max_Checkers_S1-S9',num2str(subject),'.svg']);

    % %write power values in an excel file
    % writematrix(powers_matrix,[savepath,'P_max_Checkers_S1-S9_',num2str(subject),'.csv'])
    % writematrix(powers_matrix,[savepath4,'P_max_Checkers_S1-S9_All.xls'],'Sheet',sn,'Range','A2')
    % writecell({'S1','S2','S3','S4','S5','S6','S7','S8','S9'},...
    %     [savepath4,'P_max_Checkers_S1-S9_All.xls'],'Sheet',sn,'Range','A1:I1')


    % amp_rms_new = [amp_rms(1,:);amp_rms(4:61,:)];
    % amp_rms_mean = mean(amp_rms_new,1);
    % amp_rms_sum = sum(amp_rms_new,1);

    % figure;
    % subplot(10,1,[1 9])
    % imagesc(amp_rms_new)
    % colorbar
    % title('RMS values'); hold on
    % subplot(10,1,10)
    % imagesc(amp_rms_mean)
    % colorbar
    % figure;
    % imagesc(amp_rms_sum)


    % % the same for sounds S22-S32
    % stimfrequency = 42;
    % for k = number_of_pilot_sounds+1:number_of_sounds %sound number
    %     epoch_num = round(length(F_all_filt{k})/window);
    %     % if isempty(valid{k})
    %     %     continue
    %     % end
    %     % cl ear valid_all
    %     for epoch = 1:epoch_num
    %         n = epoch - 1;
    %         F_all_epoched(:,:,epoch) = F_all_filt{k}(:,(n*window)+1:(n+1)*window);
    %         % valid_all(:,epoch) = valid{k}((n*window)+1:(n+1)*window);
    %     end
    %     % good_epochs = all(valid_all);
    %     % F_all_epoched = F_all_epoched(:,:,good_epochs);
    %
    %     F_all_epoched_mean = mean(F_all_epoched,3);
    %     epoched_signals_rms = rms(F_all_epoched_mean');
    %     amp_rms(:,k) = epoched_signals_rms';
    %
    %     if isnan(F_all_epoched_mean)
    %         continue
    %     end
    %     %estimate the spectra
    %     for i=[1,4:31]
    %         [p0,f0]=pwelch(F_all_epoched_mean(i,:),Fs,Fs/2,[],Fs);
    %         fq = f0(1):0.2:f0(end); %interpolate the data becuase there is not enough points in the spectral space
    %         pq =interp1(f0,p0,fq);
    %         p_ind = find_ind(fq, stimfrequency);
    %         power_x(i,k) = pq(p_ind);
    %     end
    % end
    % power_x = [power_x(1,:,:);power_x(4:31,:,:)];
    % power_mean = mean(power_x(:,number_of_pilot_sounds+1:number_of_sounds),1);
    % % figure;
    % % subplot(10,1,[1 9])
    % % imagesc(power_x(:,number_of_pilot_sounds+1:number_of_sounds-2))
    % % colorbar
    %
    % % subplot(10,1,10)
    % % imagesc(power_mean(1:9))
    % % colorbar
    %
    % hx = figure('Position', [700 100 600 700]);
    % % set(h, 'WindowStyle', 'Docked');
    % load colormap2.mat
    % ax1 = subplot(10,1,[1 9]);
    % imagesc(power_x(:,number_of_pilot_sounds+1:number_of_sounds));
    % % if x==1
    % %     title(['Modulation of EEG signals envelope around ', num2str(central_freq), ' Hz']); hold on
    % % else
    % %     title(['Modulation of EEG signals around ', num2str(central_freq), ' Hz']); hold on
    % % end
    % colorbar
    % colormap(cmap)
    %
    % xticks([1:number_of_sounds-number_of_pilot_sounds])
    % xticklabels({'S22','S23','S24','S25','S26','S27','S28','S29','S30','S31','S32'})
    % % xtickangle(45)
    %
    % % chanName = cell(1,size(F,1)-5);
    % for x = [1,4:size(power_x,1)+3]
    %     % for x = 1:size(F,1)
    %     chanName{x} = Channel(x).Name;
    % end
    % % chanName = chanName(~cellfun('isempty',chanName));
    % % yticks([1:size(F,1)-5]);
    % yticks([1:x]);
    % yticklabels({chanName{1},chanName{4:x}})
    %
    % for m = 0.5:32
    %     xh = linspace(0,number_of_sounds+.5);
    %     yh = m*ones(length(xh));
    %     line(xh,yh, 'Color', 'k')
    % end
    % for n = 0.5:number_of_sounds-number_of_pilot_sounds+.5
    %     yv = linspace(0,32.5);
    %     xv = n*ones(length(yv));
    %     line(xv,yv, 'Color', 'k')
    % end
    % title(['PSD values at ',num2str(stimfrequency),' Hz']); hold on
    %
    % ax2 = subplot(10,1,10);
    % imagesc(power_mean)
    % colormap(cmap)
    % hold on
    % c = colorbar;
    % % c.Limits = [0 .02];
    % for n = 0.5:number_of_sounds-number_of_pilot_sounds+.5
    %     yv = linspace(0,2);
    %     xv = n*ones(length(yv));
    %     line(xv,yv, 'Color', 'k')
    % end
    % % save(['entrainment_',subject,'.mat'], 'z_mean','-mat')
    % set(gca, 'XTickLabel', [], 'YTickLabel', [])
    %
    % saveas(hx,[savepath2,'Checker_FFR_',subject,'_S22_to_S32_at',num2str(stimfrequency),'Hz.jpg']);
    % saveas(hx,[savepath2,'Checker_FFR_',subject,'_S22_to_S32_at',num2str(stimfrequency),'Hz.svg']);
    % saveas(hx,[savepath2,'Checker_FFR_',subject,'_S22_to_S32_at',num2str(stimfrequency),'Hz.fig']);
    %
    % save([savepath2,'P_max_Checkers_S1-S21',num2str(subject),'.mat'])
    %
    % close all
    %% Plot the selected channels PSDs during rest and all stimuli
    % % channels of interest vector
    % %%Left  F7 FT9 T7 FC5 TP9  CP5  O1
    % %       7  8   12  9  13   14   18
    % %%Right F8 FT10 T8 CP6 TP10 FC6 O2
    % %       30  27  26 24   23  28  20
    % %%Central Oz
    % %         19
    % ChannelVector_L = [7,8,9,12,13,14,18];
    % ChannelVector_R = [20,23,24,26,27,28,30];
    % ChannelVector_C = 19;
    %
    % ChannelVector = [ChannelVector_L,ChannelVector_C,ChannelVector_R]; %choose which channels to use
    % % ChannelVector = [ChannelVector_R]; %choose which channels to use
    %
    % figs = figure('units','normalized','outerposition',[0 0 1 1]);
    % for k=1:number_of_pilot_sounds
    %
    %     if isnan(F_good_segments{k})
    %         continue
    %     end
    %     if size(F_good_segments{k},2) < Fs
    %         continue
    %     end
    %     ylimit=[10^-4 10^-1]; % if using logarithmic y-axis
    %     %     ylimit=[0 10^-1]; % if using linear y-axis
    %     xlimit=[0 100];
    %
    %     if k==number_of_pilot_sounds+1
    %         ax(k) = subplot(3,3,10);
    %         color_all = 'c'; color_mean = 'b';
    %         %compute PSDs
    %         [pp, f0] = psd_estimate(filepath,F_good_segments{1,k},Fs,k,ChannelVector,color_all,xlimit,ylimit);
    %         px = pp(:,ChannelVector,:);
    %         p1 = squeeze(mean(px,2));
    %         plot(f0,p1,'LineWidth',1, 'Color',color_mean)
    %         ylabel('PSD (\muV^2/Hz)')
    %         xlabel('Frequency (Hz)')
    %
    %         powers{k} = p1; %save the PSDs
    %
    %     elseif k==number_of_pilot_sounds+2
    %         ax(k) = subplot(5,5,23);
    %         color_all = 'c'; color_mean = 'b';
    %         %compute PSDs
    %         [pp, f0] = psd_estimate(filepath,F_good_segments{1,k},Fs,k,ChannelVector,color_all,xlimit,ylimit);
    %         px = pp(:,ChannelVector,:);
    %         p1 = squeeze(mean(px,2));
    %         plot(f0,p1,'LineWidth',1, 'Color',color_mean)
    %         ylabel('PSD (\muV^2/Hz)')
    %         xlabel('Frequency (Hz)')
    %
    %         powers{k} = p1; %save the PSDs
    %
    %     else
    %         ax(k) = subplot(3,3,k);
    %
    %         color_all = 'm'; color_mean = 'k';
    %         %compute PSDs
    %         [pp, f0] = psd_estimate(filepath,F_good_segments{1,k},Fs,k,ChannelVector,color_all,xlimit,ylimit);
    %         hold on
    %         px = pp(:,ChannelVector,:);
    %         p1 = squeeze(mean(px,2));
    %         for j=1:1
    %             plot(f0,p1(:,j), 'Color',color_mean)
    %             hold on
    %         end
    %         ylabel('PSD (\muV^2/Hz)')
    %         xlabel('Frequency (Hz)')
    %
    %         powers{k} = p1; %save the PSDs
    %     end
    %
    %     set(gca, 'YScale', 'log') %to get logarithmic y-axis
    %     grid(gca,'minor')
    %     drawnow
    %     ylabel('PSD (\muV^2/Hz)')
    %     xlabel('Frequency (Hz)')
    % end
    %
    % saveas(figs,[savepath,'PSDs',subject,'_S1_to_S9_selected_channels.jpg']);
    % saveas(figs,[savepath,'PSDs',subject,'_S1_to_S9_selected_channels.svg']);
    % saveas(figs,[savepath,'PSDs',subject,'_S1_to_S9_selected_channels.fig']);
    % close
    %% Creat the checkerboard diagram for 37-47 Hz rectangular waves check, individual responses
    % %%continuous method
    %     z = zeros(size(F,1),number_of_pilot_sounds,1);
    %     % central_freq = 37;
    %     freq_range = 1;
    %     %
    %
    %     for k=1:number_of_pilot_sounds %stimuli
    %         % disp(['Sound #',num2str(k)])
    %         for j=1 %trials
    %             % disp(['         trial ',num2str(j)])
    %             if ~isnan(F_good_segments{1,k})
    %                 for i=[1,4:61] %there are 32 electrodes, of which 29 for EEG
    %                     mu(i,j,k) = mean(F_good_segments{1,k}(i,:));
    %                     stdP(i,j,k) = std(F_good_segments{1,k}(i,:));
    %                 end
    %             end
    %         end
    %     end
    %
    %     mm = mean(mu,3);
    %     ss = mean(stdP,3);
    %     mm = mean(mm,2);
    %     ss = mean(ss,2);
    %     %
    %     central_frequency = 37:1:45;
    %     % central_frequency = 74:1:94;
    %     for central_freq = central_frequency
    %         for k=1:number_of_pilot_sounds %stimuli
    %             % disp(['Sound #',num2str(k)])
    %             for j=1 %trials
    %                 % disp(['         trial ',num2str(j)])
    %                 if ~isnan(F_good_segments{1,k})
    %                     if size(F_good_segments{k},2)>=Fs
    %                         for i=[1,4:61] %channels
    %                             %                 disp(['                channel ',num2str(i)])
    %                             signal = (F_good_segments{1,k}(i,:)-mm(i))/ss(i); x=2;
    %                             % [signal signaldown] = envelope(signal); x=1;
    %
    %                             [p,f0]=pwelch(signal,Fs,Fs/2,[],Fs);
    %                             fq = f0(1):0.2:f0(end); %interpolate the data becuase there is not enough points in the spectral space
    %                             pq =interp1(f0,p,fq);
    %
    %                             indlow = find_ind(fq,central_freq - freq_range);
    %                             indhigh = find_ind(fq,central_freq + freq_range);
    %
    %                             zsx = pq(indlow:indhigh);
    %                             zsx_x =fq(indlow:indhigh);
    %                             [mval,ind_max] = max(zsx);
    %
    %                             if ~isempty(zsx) &&...
    %                                     zsx(ind_max)>zsx(1) &&...
    %                                     zsx(ind_max)>zsx(end)
    %                                 %                     disp('yes')
    %                                 %                     z(i,k,j) = mean(zsx);
    %                                 yyy1 = zsx;
    %                                 xxx1 = zsx_x;
    %                                 polycoef = polyfit(xxx1,yyy1,2);
    %                                 z(i,k,j) = abs(polycoef(1))*(polycoef(1)<0);
    %
    %                                 %This is to check if the algorithm works well
    %                                 %                         fStep = (f0(indhigh)-f0(indlow))/100;
    %                                 %                         xPol = f0(indlow):fStep:f0(indhigh);
    %                                 %                         yPol = polyval(polycoef,xPol);
    %                                 %                         figure(100)
    %                                 %                         plot(xPol,yPol)
    %                                 %                         hold on
    %                                 %                         plot(xxx1,yyy1)
    %                                 %                         hold off
    %                                 %                         %pause()
    %                             end
    %                         end
    %                     end
    %                 end
    %             end
    %         end
    %
    %
    %         z_mean = squeeze(mean(z,3,'omitnan'));
    %         z_mean = [z_mean(1,:);z_mean(4:61,:)]; %exclude channels 2,3 and 32 onwards
    %         z_mean_sum = sum(z_mean,1);
    %         z_mean_sum_stim(find(central_frequency==central_freq),1,:) = z_mean_sum;
    %         % z_mean = [z_mean(1,:);z_mean(4:size(F,1)-3,:)];
    %
    %         zz_mean_sum{central_freq-36} = z_mean_sum;
    %
    %         h=figure('Position', [700 100 700 700]);
    %         % set(h, 'WindowStyle', 'Docked');
    %         load colormap.mat
    %         ax1 = subplot(10,1,[1 9]);
    %         imagesc(z_mean);
    %         if x==1
    %             title(['Modulation of EEG signals envelope around ', num2str(central_freq), ' Hz']); hold on
    %         else
    %             title(['Modulation of EEG signals around ', num2str(central_freq), ' Hz']); hold on
    %         end
    %         colorbar
    %         colormap(CustomColormap)
    %
    %         xticks([1:number_of_pilot_sounds])
    %         xticklabels({'S1','S2','S3','S4','S5','S6','S7','S8','S9'})
    %         % xtickangle(45)
    %
    %         % chanName = cell(1,size(F,1)-5);
    %         for x = [1,4:size(z_mean,1)+3]
    %             % for x = 1:size(F,1)
    %             chanName{x} = Channel(x).Name;
    %         end
    %         % chanName = chanName(~cellfun('isempty',chanName));
    %         % yticks([1:size(F,1)-5]);
    %         yticks([1:x]);
    %         yticklabels({chanName{1},chanName{4:x}})
    %
    %         for m = 0.5:64
    %             xh = linspace(0,number_of_pilot_sounds+.5);
    %             yh = m*ones(length(xh));
    %             line(xh,yh, 'Color', 'k')
    %         end
    %         for n = 0.5:number_of_pilot_sounds+.5
    %             yv = linspace(0,64.5);
    %             xv = n*ones(length(yv));
    %             line(xv,yv, 'Color', 'k')
    %         end
    %
    %         ax2 = subplot(10,1,10);
    %         imagesc(z_mean_sum)
    %         colormap(CustomColormap)
    %         xticks([1:number_of_pilot_sounds])
    %         xticklabels({'37','38','39','40','41','42','43','44','45'})
    %         hold on
    %         c = colorbar;
    %         % c.Limits = [0 .02];
    %         for n = 0.5:number_of_pilot_sounds+.5
    %             yv = linspace(0,2);
    %             xv = n*ones(length(yv));
    %             line(xv,yv, 'Color', 'k')
    %         end
    %         % save(['entrainment_',subject,'.mat'], 'z_mean','-mat')
    %         set(gca, 'XTickLabel', [], 'YTickLabel', [])
    %
    %         drawnow
    %         saveas(h,[savepath,'Checker_',subject,'_S1_to_S9_at',num2str(central_freq),'Hz.jpg']);
    %         saveas(h,[savepath,'Checker_',subject,'_S1_to_S9_at',num2str(central_freq),'Hz.svg']);
    %         saveas(h,[savepath,'Checker_',subject,'_S1_to_S9_at',num2str(central_freq),'Hz.fig']);
    %         close
    %     end
    %
    %     fig = figure;
    %     for x = 1:size(z_mean_sum_stim,1)
    %         plot(squeeze(z_mean_sum_stim(x,1,:)),'DisplayName',num2str(central_frequency(x))); hold on
    %     end
    %     legend
    %     xticks(1:number_of_pilot_sounds)
    %     xlabel("S")
    %     ylabel("Z value")
    %     grid on
    %     saveas(fig,[savepath,'Checker_',subject,'_S1_to_S21_all.jpg']);
    %     saveas(fig,[savepath,'Checker_',subject,'_S1_to_S21_all.svg']);
    %     saveas(fig,[savepath,'Checker_',subject,'_S1_to_S21_all.fig']);
    %
    %
    %     for n = 1:9
    %         zz_mean_sum_matrix(n,:) = zz_mean_sum{n};
    %     end
    %     writematrix(zz_mean_sum_matrix,[savepath,'Z_max_Checkers_S1-S9_',num2str(subject),'.csv'])
    %     writematrix(zz_mean_sum_matrix,[savepath3,'Z_max_Checkers_S1-S9_All.xls'],'Sheet',sn,'Range','A2')
    %     writecell({'S1','S2','S3','S4','S5','S6','S7','S8','S9'},...
    %         [savepath3,'Z_max_Checkers_S1-S9_All.xls'],'Sheet',sn,'Range','A1:I1')
    %
    %     hfx = figure(Name=['Z_max_Checkers_S1-S9_',num2str(subject)]);
    %     imagesc(zz_mean_sum_matrix)
    %     yticks([1:9])
    %     yticklabels({'37','38','39','40','41','42','43','44','45'})
    %     colormap(CustomColormap)
    %     grid off
    %     xticks(1:number_of_pilot_sounds)
    %     xlabel("S")
    %     ylabel('Frequency (Hz)')
    %     colorbar
    %     saveas(hfx,[savepath,'Z_max_Checkers_S1-S9',num2str(subject),'.jpg']);
    %     saveas(hfx,[savepath,'Z_max_Checkers_S1-S9',num2str(subject),'.svg']);
    %
    %     save([savepath,'Z_max_Checkers_S1-S9',num2str(subject),'.mat'])
    %% test; visualize what happens at a desired cell of the checkerboard
    % k= 29;  %sound number
    % i= 30; %channel number
    % % Spd_test = cell(1,4);
    % % S1x_test = cell(1,5);
    % j = 1; %choose trial, the lengths can be different so can not average out
    % test_signal = F_good_segments{1,k}(i,:);
    % % [test_signal env2] = envelope(test_signal);
    % % %PSD
    % % params.Fs=Fs;
    % % params.fpass=[0 100];
    % % params.tapers=[20 39];
    % % params.trialave=1;
    % % p=0.05;
    % % params.err=[1 p];
    % % params.pad=0;
    % % movingwin=[5 0.05];
    % % % for j=1:4
    % % [Spd1,f1]=mtspectrumc(test_signal,params);
    % % %      Spd_test{j} =Spd1;
    % % figure; plot_vector(Spd1,f1,'n'); hold on
    % % % drawnow
    % % % [p,f0]=pwelch(F_good_segments{1,k,j}(i,:),Fs,Fs/2,[],Fs);
    % % % end
    % % % plot_vector(mean_Spd_test,f1,'n','r');
    % %
    % % %Spectrogram
    % % [S1x,t,f]=mtspecgramc(test_signal,movingwin,params);
    % % figure; plot_matrix(S1x,t,f); colorbar;
    %
    %
    % %compute PSDs traditionally
    % figure; xlimit = [0 100];
    %
    %     [p,f0]=pwelch(test_signal,Fs,Fs/2,[],Fs);
    %     p=p./sum(p);
    %     % px(j,:) = p;
    %     plot(f0,zscore(p),'LineWidth',1, 'Color','m'); hold on
    %
    % xlim(xlimit)
    % % p_mean = mean(px,1);
    % % plot(f0,zscore(squeeze(p_mean)),'LineWidth',1.5, 'Color','k')
    %
    % ylabel('PSD (\muV^2/Hz)')
    % xlabel('Frequency (Hz)')
    % toc
    % close all
    % powers_matrix_subjects(sn,:,:) = powers_matrix;

end
toc

%%
% powers_matrix = [powers_matrix(1:11,:);powers_matrix(13:16,:);powers_matrix(19:end,:)]; %exclude a subject to check

mean_powers_matrix = mean(powers_matrix,1);

% for sound =1:13
%     mean_subjects(sound) = mean(powers_matrix(:,sound));
%     std_subjects(sound) = std(powers_matrix(:,sound));
% end
%
% for subjects = 1:34
%     for sounds =1:13
%         powers_matrix_norm(subjects, sounds) = (powers_matrix(subjects,sounds)-mean_subjects(sounds))/std_subjects(sounds);
%     end
% end
% mean_powers_matrix_norm = mean(powers_matrix_norm,1);

hh=figure('Position', [700 100 700 700]);
load colormap2.mat
ax1 = subplot(10,1,[1 9]);
imagesc(powers_matrix)

% if x==1
%     title(['Modulation of EEG signals envelope around ', num2str(central_freq), ' Hz']); hold on
% else
%     title(['Modulation of EEG signals around ', num2str(central_freq), ' Hz']); hold on
% end
colorbar
colormap(cmap)

xticks([1:number_of_sounds])
xticklabels({'S1','S2','S3','S4','S5','S6','S7','S8','S9','S10','S11','S12','S13'})
% xtickangle(45)

% chanName = cell(1,size(F,1)-5);
% for x = [1,4:size(power,1)+3]
%     % for x = 1:size(F,1)
%     chanName{x} = Channel(x).Name;
% end
% chanName = chanName(~cellfun('isempty',chanName));
% yticks([1:size(F,1)-5]);
yticks(1:number_of_subjects);
yticklabels(subject_vector)

for m = 0.5:number_of_subjects
    xh = linspace(0,number_of_sounds+.5);
    yh = m*ones(length(xh));
    line(xh,yh, 'Color', 'k')
end
for n = 0.5:number_of_sounds+.5
    yv = linspace(0,number_of_subjects+.5);
    xv = n*ones(length(yv));
    line(xv,yv, 'Color', 'k')
end
colorbar
title(['PSD values at ',num2str(stimfreq),' Hz']); hold on


ax2 = subplot(10,1,10);
imagesc(mean_powers_matrix)
colormap(cmap)
xticks([1:number_of_sounds])
% xticklabels({'37','38','39','40','41','42','43','44','45'})
hold on
c = colorbar;
% c.Limits = [0 .02];
for n = 0.5:number_of_sounds+.5
    yv = linspace(0,2);
    xv = n*ones(length(yv));
    line(xv,yv, 'Color', 'k')
end
% save(['entrainment_',subject,'.mat'], 'z_mean','-mat')
set(gca, 'XTickLabel', [], 'YTickLabel', [])

drawnow
saveas(hh,[savepath3,'Checker_FFR_All_S1_to_S13_at',num2str(stimfreq),'Hz.jpg']);
saveas(hh,[savepath3,'Checker_FFR_All_S1_to_S13_at',num2str(stimfreq),'Hz.svg']);
saveas(hh,[savepath3,'Checker_FFR_All_S1_to_S13_at',num2str(stimfreq),'Hz.fig']);

%%stats
[h56, pval56] = ttest2(powers_matrix(:,5),powers_matrix(:,6));
[h57, pval57] = ttest2(powers_matrix(:,5),powers_matrix(:,7));
[h67, pval67] = ttest2(powers_matrix(:,6),powers_matrix(:,7));

[h810, pval810] = ttest2(powers_matrix(:,8),powers_matrix(:,10));
[h89, pval89] = ttest2(powers_matrix(:,8),powers_matrix(:,9));
[h910, pval910] = ttest2(powers_matrix(:,9),powers_matrix(:,10));

[h1112, pval1112] = ttest2(powers_matrix(:,11),powers_matrix(:,12));
[h1113, pval1113] = ttest2(powers_matrix(:,11),powers_matrix(:,13));
[h1213, pval1213] = ttest2(powers_matrix(:,12),powers_matrix(:,13));

%normality test
for k=1:number_of_sounds
    p_normality(k) = kstest(powers_matrix(:,k));
end
%perform Kruskal-Wallis test
for k=1:number_of_sounds
    for j=1:number_of_sounds
        xy = [powers_matrix(:,k),powers_matrix(:,j)];
        p_kw(j,k) = kruskalwallis(xy,[],'off');
    end
end

%Read-Beta
P_tone = [powers_matrix(:,1);powers_matrix(:,2)];
P_wn = [powers_matrix(:,3);powers_matrix(:,4)];
P_bus=[powers_matrix(:,5);powers_matrix(:,6);powers_matrix(:,7)];
P_cocktail=[powers_matrix(:,8);powers_matrix(:,9);powers_matrix(:,10)];
P_street=[powers_matrix(:,11);powers_matrix(:,12);powers_matrix(:,13)];
g1 = repmat({'42 Hz'},size(powers_matrix,1),1);
g2 = repmat({'42*6 Hz'},size(powers_matrix,1),1);
g3 = repmat({'White noise*42'},size(powers_matrix,1),1);
g4 = repmat({'White noise*42*6'},size(powers_matrix,1),1);
g5 = repmat({'Bus*42'},size(powers_matrix,1),1);
g6 = repmat({'Bus*42*6'},size(powers_matrix,1),1);
g7 = repmat({'Bus sham'},size(powers_matrix,1),1);
g8 = repmat({'Cocktail*42'},size(powers_matrix,1),1);
g9 = repmat({'Cocktail*42*6'},size(powers_matrix,1),1);
g10 = repmat({'Cocktail sham'},size(powers_matrix,1),1);
g11 = repmat({'Street*42'},size(powers_matrix,1),1);
g12 = repmat({'Street*42*6'},size(powers_matrix,1),1);
g13 = repmat({'Street sham'},size(powers_matrix,1),1);
gtone = [g1;g2];
gwn = [g3;g4];
gbus= [g5; g6; g7];
gcocktail = [g8; g9; g10];
gstreet  = [g11; g12; g13];
xl=[.25, .4, .55];
xh=[1.25, 1.4, 1.55];
xx = [2.25, 2.4, 2.55];
figzz=figure; title('Level of entrainment of brain acitivty at 42 Hz'); hold on
bx1=boxplot(P_bus,gbus,'OutlierSize',8,'widths',.05, 'Positions',xl); %,'Notch','on')%,'PlotStyle','compact'); hold on;
hold on
bx2=boxplot(P_cocktail,gcocktail,'OutlierSize',8,'widths',.05, 'Positions',xh); %,'Notch','on')%,'PlotStyle','compact'); hold on;
hold on
bx3=boxplot(P_street,gstreet,'OutlierSize',8,'widths',.05, 'Positions',xx);
ylabel('Power (dB)')
%                     axs =axes; axs.XTick=1:2:19;
% ylim([10 30])
xlim([0 2.8])
xticks([.25, .4, .55, 1.25, 1.4, 1.55, 2.25, 2.4, 2.55])
xticklabels({'Bus*42','Bus*42*6','Bus sham','Cocktail*42','Cocktail*42*6','Cocktail sham','Street*42','Street*42*6','Street sham'})
hold on
plot(xl,mean_powers_matrix(5:7),'dm','LineWidth',1)
hold on
plot(xh,mean_powers_matrix(8:10),'dr','LineWidth',1)
hold on
plot(xx,mean_powers_matrix(11:13),'db','LineWidth',1)
% set(gca,'Xtick',1:2:9,'FontWeight','bold','FontSize',12); %,'LineWidth',1)
set(bx1,'LineWidth',1)
set(bx2,'LineWidth',1)
set(bx3,'LineWidth',1)
% legend({'Low beta peak mean at rest','High beta peak mean at rest','Beta peak mean during reading'})

saveas(figzz,[savepath3,'boxplots_bus_cocktail_street.jpg']);
saveas(figzz,[savepath3,'boxplots_bus_cocktail_street.svg']);
saveas(figzz,[savepath3,'boxplots_bus_cocktail_street.fig']);


xll=[.25, .4];
xhh=[1.25, 1.4];
xlm=[2.25, 2.4, 2.55];
xhm=[3.25, 3.4, 3.55];
xxm = [4.25, 4.4, 4.55];
figzx=figure; title('Level of entrainment of brain acitivty at 42 Hz'); hold on
abx1=boxplot(P_bus,gbus,'OutlierSize',8,'widths',.05, 'Positions',xlm); %,'Notch','on')%,'PlotStyle','compact'); hold on;
hold on
abx2=boxplot(P_cocktail,gcocktail,'OutlierSize',8,'widths',.05, 'Positions',xhm); %,'Notch','on')%,'PlotStyle','compact'); hold on;
hold on
abx3=boxplot(P_street,gstreet,'OutlierSize',8,'widths',.05, 'Positions',xxm);
hold on;
abx4=boxplot(P_tone,gtone,'OutlierSize',8,'widths',.05, 'Positions',xll);
hold on;
abx5=boxplot(P_wn,gwn,'OutlierSize',8,'widths',.05, 'Positions',xhh);
ylabel('Power (dB)')
%                     axs =axes; axs.XTick=1:2:19;
% ylim([10 30])
xlim([0 4.8])
xticks([xll, xhh, xlm, xhm, xxm])
xticklabels({'42 Hz tone','42*6 Hz tone','White noise*42','White noise*42*6','Bus*42','Bus*42*6','Bus sham','Cocktail*42','Cocktail*42*6','Cocktail sham','Street*42','Street*42*6','Street sham'})
hold on
plot(xlm,mean_powers_matrix(5:7),'dm','LineWidth',1)
hold on
plot(xhm,mean_powers_matrix(8:10),'dr','LineWidth',1)
hold on
plot(xxm,mean_powers_matrix(11:13),'db','LineWidth',1)
plot(xll,mean_powers_matrix(1:2),'dg','LineWidth',1)
hold on
plot(xhh,mean_powers_matrix(3:4),'dc','LineWidth',1)
hold on
% set(gca,'Xtick',1:2:9,'FontWeight','bold','FontSize',12); %,'LineWidth',1)
set(abx1,'LineWidth',1)
set(abx2,'LineWidth',1)
set(abx3,'LineWidth',1)
set(abx4,'LineWidth',1)
set(abx5,'LineWidth',1)
saveas(figzx,[savepath3,'boxplots_all.jpg']);
saveas(figzx,[savepath3,'boxplots_all.svg']);
saveas(figzx,[savepath3,'boxplots_all.fig']);


save analysis_all


%    hg = figure;
%    for sn = 1:15
%        powers_matrixx = squeeze(powers_matrix_subjects(sn,:,:));
%        ax(k) = subplot(3,5,sn);
%        imagesc(powers_matrixx)
%        yticks([1:9])
%        yticklabels({'37','38','39','40','41','42','43','44','45'})
%        % colormap(cmap)
%        grid off
%        xticks(1:number_of_pilot_sounds)
%        xlabel("S")
%        ylabel('Frequency (Hz)')
%        colorbar
%        title(subject_vactor{sn})
%        hold on
%    end
%
% save([savepath4,'data'])
%% Creat the checkerboard diagram for 42 Hz in different environments

%     % z_n = zeros(size(F,1),number_of_sounds-number_of_pilot_sounds,number_of_trials);
%     central_freq = 42;
%     freq_range = 1;
%     %
%
%     for k=number_of_pilot_sounds+1:number_of_sounds %stimuli
%         % disp(['Sound #',num2str(k)])
%         for j=1 %trials
%             % disp(['         trial ',num2str(j)])
%             if ~isnan(F_good_segments{1,k})
%                 for i=[1,4:31]
%                     mu(i,j,k) = mean(F_good_segments{1,k}(i,:));
%                     stdP(i,j,k) = std(F_good_segments{1,k}(i,:));
%                 end
%             end
%         end
%     end
%
%     mm = mean(mu,3);
%     ss = mean(stdP,3);
%     mm = mean(mm,2);
%     ss = mean(ss,2);
%     %
%
%     for k=number_of_pilot_sounds+1:number_of_sounds %stimuli
%         % disp(['Sound #',num2str(k)])
%         for j=number_of_trials %trials
%             % disp(['         trial ',num2str(j)])
%             if ~isnan(F_good_segments{1,k})
%                 if size(F_good_segments{k},2)>=Fs
%                     for i=[1,4:31] %channels
%                         %                 disp(['                channel ',num2str(i)])
%                         signal = (F_good_segments{1,k}(i,:)-mm(i))/ss(i); x=2;
%                         % [signal signaldown] = envelope(signal); x=1;
%
%                         [p,f0]=pwelch(signal,Fs,Fs/2,[],Fs);
%                         fq = f0(1):0.2:f0(end); %interpolate the data becuase there is not enough points in the spectral space
%                         pq =interp1(f0,p,fq);
%
%                         indlow = find_ind(fq,central_freq - freq_range);
%                         indhigh = find_ind(fq,central_freq + freq_range);
%
%                         zsx = pq(indlow:indhigh);
%                         zsx_x =fq(indlow:indhigh);
%                         [mval,ind_max] = max(zsx);
%
%                         if ~isempty(zsx) &&...
%                                 zsx(ind_max)>zsx(1) &&...
%                                 zsx(ind_max)>zsx(end)
%                             %                     disp('yes')
%                             %                     z(i,k,j) = mean(zsx);
%                             yyy1 = zsx;
%                             xxx1 = zsx_x;
%                             polycoef = polyfit(xxx1,yyy1,2);
%                             z_n(i,k,j) = abs(polycoef(1))*(polycoef(1)<0);
%
%                             %This is to check if the algorithm works well
%                             %                         fStep = (f0(indhigh)-f0(indlow))/100;
%                             %                         xPol = f0(indlow):fStep:f0(indhigh);
%                             %                         yPol = polyval(polycoef,xPol);
%                             %                         figure(100)
%                             %                         plot(xPol,yPol)
%                             %                         hold on
%                             %                         plot(xxx1,yyy1)
%                             %                         hold off
%                             %                         %pause()
%                         end
%                     end
%                 end
%             end
%         end
%     end
%
%
%     z_mean_n = squeeze(mean(z_n,3,'omitnan'));
%     z_mean_n = [z_mean_n(1,:);z_mean_n(4:31,:)]; %exclude channels 2,3 and 32 onwards
%     z_mean_sum_n = sum(z_mean_n,1);
%     % z_mean = [z_mean(1,:);z_mean(4:size(F,1)-3,:)];
%
%     hx = figure('Position', [700 100 600 700]);
%     % set(h, 'WindowStyle', 'Docked');
%     load colormap.mat
%     ax1 = subplot(10,1,[1 9]);
%     imagesc(z_mean_n(:,number_of_pilot_sounds+1:number_of_sounds-1));
%     if x==1
%         title(['Modulation of EEG signals envelope around ', num2str(central_freq), ' Hz']); hold on
%     else
%         title(['Modulation of EEG signals around ', num2str(central_freq), ' Hz']); hold on
%     end
%     colorbar
%     colormap(CustomColormap)
%
%     xticks([1:number_of_sounds-number_of_pilot_sounds])
%     xticklabels({'S22','S23','S24','S25','S26','S27','S28','S29','S30','S31','S32'})
%     % xtickangle(45)
%
%     % chanName = cell(1,size(F,1)-5);
%     for x = [1,4:size(z_mean_n,1)+3]
%         % for x = 1:size(F,1)
%         chanName{x} = Channel(x).Name;
%     end
%     % chanName = chanName(~cellfun('isempty',chanName));
%     % yticks([1:size(F,1)-5]);
%     yticks([1:x]);
%     yticklabels({chanName{1},chanName{4:x}})
%
%     for m = 0.5:32
%         xh = linspace(0,number_of_sounds+.5);
%         yh = m*ones(length(xh));
%         line(xh,yh, 'Color', 'k')
%     end
%     for n = 0.5:number_of_sounds-number_of_pilot_sounds+.5
%         yv = linspace(0,32.5);
%         xv = n*ones(length(yv));
%         line(xv,yv, 'Color', 'k')
%     end
%
%     ax2 = subplot(10,1,10);
%     imagesc(z_mean_sum_n(number_of_pilot_sounds+1:number_of_sounds-1))
%     colormap(CustomColormap)
%     hold on
%     c = colorbar;
%     % c.Limits = [0 .02];
%     for n = 0.5:number_of_sounds-number_of_pilot_sounds+.5
%         yv = linspace(0,2);
%         xv = n*ones(length(yv));
%         line(xv,yv, 'Color', 'k')
%     end
%     % save(['entrainment_',subject,'.mat'], 'z_mean','-mat')
%     set(gca, 'XTickLabel', [], 'YTickLabel', [])
%
%     saveas(hx,[savepath,'Checker_',subject,'_S22_to_S32_at',num2str(central_freq),'Hz.jpg']);
%     saveas(hx,[savepath,'Checker_',subject,'_S22_to_S32_at',num2str(central_freq),'Hz.svg']);
%     saveas(hx,[savepath,'Checker_',subject,'_S22_to_S32_at',num2str(central_freq),'Hz.fig']);
%
%     close all
%     toc
%     beep
% % end
% toc
%%
% %% Band powers
% for k=1:15 %stimuli and rest
%     disp(['Sound #',num2str(k)])
%     for j=1:number_of_trials %trials
%         disp(['         trial ',num2str(j)])
%         if ~isnan(F_good_segments{1,k,j})
%             for i=1:64
%             mu(i,j,k) = mean(F_good_segments{1,k,j}(i,:));
%             stdP(i,j,k) = std(F_good_segments{1,k,j}(i,:));
%             end
%         end
%     end
% end
%
% mm = mean(mu,3);
% ss = mean(stdP,3);
% mm = mean(mm,2);
% ss = mean(ss,2);
%
% PWs = zeros(1,15,5,64);
% for k=1:15
%     disp(['Sound #',num2str(k)])
%     for j=1:5
%         disp(['     trial #',num2str(j)])
%         if ~isnan(F_good_segments{1,k,j}) %&& ~isempty(F_good_segments{1,k,j})
%             for i=[1,4:61] %channels
%                 signal = (F_good_segments{1,k,j}(i,:)-mm(i))/ss(i);
%                 [signal signaldown] = envelope(signal);
%                 %Compute psd
%                 [p0,f0]=pwelch(signal,1*Fs,Fs/2,[],Fs);
%                 %%compute the integral (total power as the normalization factor)
%                 tot_interval=find(f0>=1 & f0<100); %tot_interval=[tot_interval; find(f0>=145 & f0<400)];
%                 LFP_total_power=trapz(p0(tot_interval))*1e6; %to express the power in V^2
%                 p0 = p0/LFP_total_power;
%                 for nb = 1:6
%                     if nb ==1
%                         band_interval = find(f0>=1 & f0<4); %delta band
%                     elseif nb==2
%                         band_interval = find(f0>=4 & f0<7); %theta band
%                     elseif nb==3
%                         band_interval = find(f0>=7 & f0<12); %alpha band
%                     elseif nb==4
%                         band_interval = find(f0>=12 & f0<30); %beta band
% %                     elseif nb==5
% %                         band_interval = find(f0>=30 & f0<80); %gamma band
%                     elseif nb==5
%                         band_interval = find(f0>=30 & f0<48); %Low gamma band
%                     elseif nb==6 %%there is a notch filter at 50 Hz with 2 Hz range on each side
%                         band_interval = find(f0>=52 & f0<100); %High gamma band
%                     end
%
%                     PWs(1,k,j,i,nb) = trapz(p0(band_interval))*1e6; %/LFP_total_power;
%                     % PWs(1,k,j,i,nb) = smooth(PWs(1,k,j,i,nb));
%                 end
%             end
%         else
%             PWs(1,k,j,:,:) = NaN;
%         end
%     end
% end
%
% PWs_mean_trial = mean(PWs, 3, "omitnan"); %average over trials
%
% % zz = zscore(z_mean);
% % high_channels = zeros(1,59);
% % for i =1:59
% %     if mean(zz(i,:),2) > .5
% %         high_channels(i) = i;
% %     end
% % end
% % high_channels = high_channels(high_channels~=0);
% % PWs_mean_trial_SelectedChans = PWs_mean_trial(1,:,1,high_channels,:);
% % % PWs_mean_trial_channels = mean(PWs_mean_trial_SelectedChans,4); %take another mean (?)
%
% % PWs_mean_trial_SelectedChans = sum(PWs_mean_trial,4); %sum over all channels instead of selecting ssome channels (two lines above)
%
% %select EEG channels
% eeg_channels = [1,4:61];
% PWs_mean_trial_SelectedChans = PWs_mean_trial(1,:,1,eeg_channels,:);
%
% PWs_k_i_nb = squeeze(PWs_mean_trial_SelectedChans);
%
% %define the bands
% % deltaPower = zeros(15,length(high_channels));
% % thetaPower = zeros(15,length(high_channels));
% % alphaPower = zeros(15,length(high_channels));
% % betaPower  = zeros(15,length(high_channels));
% % lgammaPower = zeros(15,length(high_channels));
% % hgammaPower = zeros(15,length(high_channels));
% deltaPower = zeros(15,length(eeg_channels));
% thetaPower = zeros(15,length(eeg_channels));
% alphaPower = zeros(15,length(eeg_channels));
% betaPower  = zeros(15,length(eeg_channels));
% lgammaPower = zeros(15,length(eeg_channels));
% hgammaPower = zeros(15,length(eeg_channels));
% PPsDelta = []; PPsTheta = []; PPsAlpha = []; PPsBeta = []; PPsLgamma = []; PPsHgamma = [];
% for k=1:15
%     deltaPower(k,:) = PWs_k_i_nb(k,:,1);
%     thetaPower(k,:) = PWs_k_i_nb(k,:,2);
%     alphaPower(k,:) = PWs_k_i_nb(k,:,3);
%     betaPower(k,:)  = PWs_k_i_nb(k,:,4);
%     lgammaPower(k,:) = PWs_k_i_nb(k,:,5);
%     hgammaPower(k,:) = PWs_k_i_nb(k,:,6);
%     %below here for the box plots
%     PPsDelta=[PPsDelta; deltaPower(k,:)'];
%     PPsTheta=[PPsTheta; thetaPower(k,:)'];
%     PPsAlpha=[PPsAlpha; alphaPower(k,:)'];
%     PPsBeta=[PPsBeta; betaPower(k,:)'];
%     PPsLgamma=[PPsLgamma; lgammaPower(k,:)'];
%     PPsHgamma=[PPsHgamma; hgammaPower(k,:)'];
% end
%
% %% Stats
%
% for k=1:13
%     [hd(k),pvd(k)]= ttest2(deltaPower(k,:),deltaPower(14,:),'Alpha',0.01); %to compare during stims with the rest state
%     [ht(k),pvt(k)]= ttest2(thetaPower(k,:),thetaPower(14,:),'Alpha',0.01);
%     [ha(k),pva(k)]= ttest2(alphaPower(k,:),alphaPower(14,:),'Alpha',0.01);
%     [hb(k),pvb(k)]= ttest2(betaPower(k,:),betaPower(14,:),'Alpha',0.01);
%     [hg1(k),pvg1(k)]= ttest2(lgammaPower(k,:),lgammaPower(14,:),'Alpha',0.01);
%     [hg2(k),pvg2(k)]= ttest2(hgammaPower(k,:),hgammaPower(14,:),'Alpha',0.01);
% end
%
% %% plot the boxes
%
% g1 = repmat({'S1'},size(deltaPower,2),1);
% g2 = repmat({'S2'},size(deltaPower,2),1);
% g3 = repmat({'S3'},size(deltaPower,2),1);
% g4 = repmat({'S4'},size(deltaPower,2),1);
% g5 = repmat({'S5'},size(deltaPower,2),1);
% g6 = repmat({'S6'},size(deltaPower,2),1);
% g7 = repmat({'S7'},size(deltaPower,2),1);
% g8 = repmat({'S8'},size(deltaPower,2),1);
% g9 = repmat({'S9'},size(deltaPower,2),1);
% g10 = repmat({'S10'},size(deltaPower,2),1);
% g11 = repmat({'S11'},size(deltaPower,2),1);
% g12 = repmat({'S12'},size(deltaPower,2),1);
% g13 = repmat({'S13'},size(deltaPower,2),1);
% g14 = repmat({'Rest_pre'},size(deltaPower,2),1);
% g15 = repmat({'Rest_post'},size(deltaPower,2),1);
%
% g = [g1; g2; g3; g4; g5; g6; g7; g8; g9; g10; g11; g12; g13; g14; g15];
%
% xl=1:15;
% % xr=[1.25,3.25,5.25,7.25,9.25,11.25,13.25];
% figure('units','normalized','outerposition',[0 0 1 1]);
% ax1 = subplot(3,2,1);
% title('Delta band power distributions during different sound modulations and rests'); hold on
% bx1 = boxplot(PPsDelta,g,...
%             'OutlierSize',8,'widths',.25, 'Positions',xl,'OutlierSize',4); %,'Notch','on')%,'PlotStyle','compact');
% hold on;
% for k=1:13
%     if hd(k)==1
%         scatter(k, 0, 'filled', 'k'); hold on
%     end
% end
% ylabel('Power (\muV^2)')
% ylim([0 0.3])
% hold on
% for k=1:15
%     plot(xl(k), mean(deltaPower(k,:)),'dr','LineWidth',1); hold on
% end
% set(gca,'Xtick',1:1:15,'FontWeight','bold','FontSize',12); %,'LineWidth',1)
% set(bx1,'LineWidth',1)
% % legend({'Rest mean','Read mean'})
%
% ax2 = subplot(3,2,2);
% title('Theta band power distributions during different sound modulations and rests'); hold on
% bx2 = boxplot(PPsTheta,g,...
%             'OutlierSize',8,'widths',.25, 'Positions',xl,'OutlierSize',4); %,'Notch','on')%,'PlotStyle','compact'); hold on;
% hold on;
% for k=1:13
%     if ht(k)==1
%         scatter(k, 0, 'filled', 'k'); hold on
%     end
% end
% ylabel('Power (\muV^2)')
% ylim([0 0.1])
% hold on
% for k=1:15
%     plot(xl(k), mean(thetaPower(k,:)),'dr','LineWidth',1); hold on
% end
% set(gca,'Xtick',1:1:15,'FontWeight','bold','FontSize',12); %,'LineWidth',1)
% set(bx2,'LineWidth',1)
% % legend({'Rest mean','Read mean'})
%
% ax3 = subplot(3,2,3);
% title('Alpha band power distributions during different sound modulations and rests'); hold on
% bx3 = boxplot(PPsAlpha,g,...
%             'OutlierSize',8,'widths',.25, 'Positions',xl,'OutlierSize',4); %,'Notch','on')%,'PlotStyle','compact'); hold on;
% hold on;
% for k=1:13
%     if ha(k)==1
%         scatter(k, 0, 'filled', 'k'); hold on
%     end
% end
% ylabel('Power (\muV^2)')
% ylim([0 0.2])
% hold on
% for k=1:15
%     plot(xl(k), mean(alphaPower(k,:)),'dr','LineWidth',1); hold on
% end
% set(gca,'Xtick',1:1:15,'FontWeight','bold','FontSize',12); %,'LineWidth',1)
% set(bx3,'LineWidth',1)
% % legend({'Rest mean','Read mean'})
%
% ax4 = subplot(3,2,4);
% title('Beta band power distributions during different sound modulations and rests'); hold on
% bx4 = boxplot(PPsBeta,g,...
%             'OutlierSize',8,'widths',.25, 'Positions',xl,'OutlierSize',4); %,'Notch','on')%,'PlotStyle','compact'); hold on;
% hold on;
% for k=1:13
%     if hb(k)==1
%         scatter(k, 0, 'filled', 'k'); hold on
%     end
% end
% ylabel('Power (\muV^2)')
% ylim([0 0.6])
% hold on
% for k=1:15
%     plot(xl(k), mean(betaPower(k,:)),'dr','LineWidth',1); hold on
% end
% set(gca,'Xtick',1:1:15,'FontWeight','bold','FontSize',12); %,'LineWidth',1)
% set(bx4,'LineWidth',1)
% % legend({'Rest mean','Read mean'})
%
% ax5 = subplot(3,2,5);
% title('Low gamma band power distributions during different sound modulations and rests'); hold on
% bx5 = boxplot(PPsLgamma,g,...
%             'OutlierSize',8,'widths',.25, 'Positions',xl,'OutlierSize',4); %,'Notch','on')%,'PlotStyle','compact'); hold on;
% hold on;
% for k=1:13
%     if hg1(k)==1
%         scatter(k, 0, 'filled', 'k'); hold on
%     end
% end
% ylabel('Power (\muV^2)')
% ylim([0 0.3])
% hold on
% for k=1:15
%     plot(xl(k), mean(lgammaPower(k,:)),'dr','LineWidth',1); hold on
% end
% set(gca,'Xtick',1:1:15,'FontWeight','bold','FontSize',12); %,'LineWidth',1)
% set(bx5,'LineWidth',1)
% % legend({'Rest mean','Read mean'})
%
% ax6 = subplot(3,2,6);
% title('High gamma band power distributions during different sound modulations and rests'); hold on
% bx6 = boxplot(PPsHgamma,g,...
%             'OutlierSize',8,'widths',.25, 'Positions',xl,'OutlierSize',4); %,'Notch','on')%,'PlotStyle','compact'); hold on;
% hold on;
% for k=1:13
%     if hg2(k)==1
%         scatter(k, 0, 'filled', 'k'); hold on
%     end
% end
% ylabel('Power (\muV^2)')
% ylim([0 .6])
% hold on
% for k=1:15
%     plot(xl(k), mean(hgammaPower(k,:)),'dr','LineWidth',1); hold on
% end
% set(gca,'Xtick',1:1:15,'FontWeight','bold','FontSize',12); %,'LineWidth',1)
% set(bx6,'LineWidth',1)
% % legend({'Rest mean','Read mean'})
%
% %% Sound check
% stimfilepath = '/Users/amirali/Desktop/UCC Work/55-75_Healthy_FrequencyOptimisation/Phase 1.3 gamma tuning and stim refining/';
%
% for k=22:number_of_sounds
% [y{k},srate(k)] = audioread([stimfilepath,'S',num2str(k),'.wav']);
% [y_env{k} x_env{k}]= envelope(y{k}(:,2));
% end
%
% %sounds time series and their envelopes
% figure('units','normalized','outerposition',[0 0 1 1]);
% for k=22:number_of_sounds
%     ax(k) = subplot(4,3,k-21);
%     tstim = 1/srate(k):1/srate(k):size(y{k},1)/srate(k);
%     if k==22
%         title('broadband noise * 42 * 6 Hz'); hold on
%     elseif k==23
%         title('broadband noise * 42 Hz'); hold on
%     elseif k==24
%         title('Cocktail party * 42 * 6 Hz'); hold on
%     elseif k==25
%         title('Cocktail party * 42 Hz'); hold on
%     elseif k==26
%         title('broadband noise missing fundamental'); hold on
%     elseif k==27
%         title('Cocktail party missing fundamental'); hold on
%     elseif k==28
%         title('Cocktail party sham'); hold on
%     elseif k==29
%         title('42 Hz rectangular wave modulated by 6 Hz with reverb'); hold on
%     elseif k==30
%         title('42 Hz rectangular wave with reverb'); hold on
%     elseif k==31
%         title('Cocktail party CAMSSII method mod only'); hold on
%     elseif k==32
%         title('Cocktail party CAMSSII method complete'); hold on
%     end
%     plot(tstim, y{k}(:,2)); hold on
%     plot(tstim, y_env{k})
%     xlim([10.45 10.5])
%     ylabel(['S ',num2str(k)])
%     zoom xon
%     set(gca, 'FontWeight', 'bold')
% end
%
% %sounds PSDs and PSDs of their envelopes
% figure('units','normalized','outerposition',[0 0 1 1]);
% for k=22:number_of_sounds
%     [p0,f0]=pwelch(y{k}(:,2),1*srate(k),srate(k)/2,[],srate(k));
%     [p1,f1]=pwelch(y_env{k},1*srate(k),srate(k)/2,[],srate(k));
%     bax(k) = subplot(4,3,k-21);
%     if k==22
%         title('broadband noise * 42 * 6 Hz'); hold on
%     elseif k==23
%         title('broadband noise * 42 Hz'); hold on
%     elseif k==24
%         title('Cocktail party * 42 * 6 Hz'); hold on
%     elseif k==25
%         title('Cocktail party * 42 Hz'); hold on
%     elseif k==26
%         title('broadband noise missing fundamental'); hold on
%     elseif k==27
%         title('Cocktail party missing fundamental'); hold on
%     elseif k==28
%         title('Cocktail party sham'); hold on
%     elseif k==29
%         title('42 Hz rectangular wave modulated by 6 Hz with reverb'); hold on
%     elseif k==30
%         title('42 Hz rectangular wave with reverb'); hold on
%     elseif k==31
%         title('Cocktail party CAMSSII method mod only'); hold on
%     elseif k==32
%         title('Cocktail party CAMSSII method complete'); hold on
%     end
%     plot(f0,p0, 'LineWidth',1); hold on
%     plot(f1,p1, 'LineWidth',1)
%     xlim([2 200])
%     ylim([0 10^-3])
%     ylabel(['S ',num2str(k)])
%     zoom xon
%     set(gca, 'FontWeight', 'bold')
% end
%
% %%
% %PSDs test for smaller windows
% k = 1;
% i = 13; %TP9
% j = 5;
%
% %go over every second of the stimulus, find the peak, estimate wavelet of
% %the response (EEG) around that peak, find its envelope and estimate its
% %PSD:
%
% figure;
% for m = 1:round(size(S_good_segments{1,k},2)/srate(k))-1
% %Analyze Sound
%     period = m*srate(k):(m+1)*srate(k)-1; %the period in which we find the peak
%     period_length = 1; %in seconds
%     [p0,f0]=pwelch(S_good_segments{1,k}(2, period),period_length*srate(k),period_length*srate(k)/2,[],srate(k));
%     ax1 = subplot(3,1,1);
%     title(['Sound #', num2str(k),' PSD']); hold on
%     plot(f0,p0, 'LineWidth',1); hold on
%     xlim([1 700])
%     % zoom xon
%     [M,I] = max(p0(find_ind(f0,5):find_ind(f0,200))); %find the maximum in the range 5-200 Hz
%     fpeak = f0(find_ind(f0,5)+I-1);
%
%     % fpeak2 = 42;
%
% %Analyze EEG
%     period_F = m*Fs:(m+1)*Fs-1; %the corresponding period in F
%     % for i=[1,4:59]
%     for i=13
%         test_wavelet = F_good_segments{1,k}(i,period_F);
%         wvl_test = morlet_wavelet(test_wavelet,Fs,fpeak);
%         rwvl=squeeze(real(wvl_test(1,1,:)));
%         rwvl=rwvl(~isnan(rwvl));
%         rwvl=zscore(rwvl);
%         % [burst_envelope,ylo]=envelope(rwvl);
%         burst_envelope = rwvl;
%         if length(burst_envelope) < period_length*Fs
%             [p10,f10]=pwelch(burst_envelope,length(burst_envelope),period_length*Fs/2,[],Fs);
%         else
%             [p10,f10]=pwelch(burst_envelope,period_length*Fs,period_length*Fs/2,[],Fs);
%         end
%         ax2 = subplot(3,1,2);
%         title('EEG wavelet envelope PSD at the peak frequency of the sound for one second'); hold on
%         plot(f10,p10); hold on
%         % xlim([1 700])
%         xlim([2 100])
%         drawnow
%
%         if length(test_wavelet) < period_length*Fs
%             [p11,f11]=pwelch(test_wavelet,length(test_wavelet),period_length*Fs/2,[],Fs);
%         else
%             [p11,f11]=pwelch(test_wavelet,period_length*Fs,period_length*Fs/2,[],Fs);
%         end
%         ax3 = subplot(3,1,3);
%         title('EEG PSD during each second of the sound'); hold on
%         plot(f11,p11); hold on
%         xlim([2 100])
%         drawnow
%     end
% end
%
%
%
% %%
% clear rwvl p10 f10 pwavelet fpeak pwave
% % ii=[1,4:61];
% % ii=13;
% ii=[8,9,10,27,28,37,38,56,57]; %channels FCz, FC3-FC6 and FT7-FT10
% % Pw = zeros(13,length(i),3);
% for k=1:13 %:13 %sound number
%     % figure;
%     disp(k)
%     for j=1:5  %trial number
%         % i=13; %channel number
%         % pwavelet = zeros(round(size(S_good_segments{1,k,j},2)/srate(k))-1,length(i),91,2049);
%         for i= ii
%             for m = 1:round(size(S_good_segments{1,k,j},2)/srate(k))-1
%                 %Analyze EEG
%                 period_F = (m-1)*Fs+1:(m)*Fs-1; %the corresponding period in F
%                 % for i=[1,4:59]
%                 test_wavelet = F_good_segments{1,k,j}(i,period_F);
%                 for fpeak = 1:1:100
%                     wvl_test = morlet_wavelet(test_wavelet,Fs,fpeak);
%                     rwvl=squeeze(real(wvl_test(1,1,:)));
%                     rwvl=rwvl(~isnan(rwvl));
%                     rwvl=zscore(rwvl);
%                     % [burst_envelope,ylo]=envelope(rwvl);
%                     burst_envelope = rwvl;
%                     if ~isempty(burst_envelope) && length(burst_envelope) > 1*Fs
%                         [p10,f10]=pwelch(burst_envelope,1*Fs/2,1*Fs/4,[],Fs);
%                         pwavelet(k,i,j,m, fpeak) = p10(find_ind(f10, fpeak));
%                     elseif ~isempty(burst_envelope) && length(burst_envelope) < 1*Fs
%                         [p10,f10]=pwelch(burst_envelope,round(length(burst_envelope)/2),1*round(length(burst_envelope)/4),[],Fs);
%                         pwavelet(k,i,j,m,fpeak) = p10(find_ind(f10, fpeak));
%                     else
%                         pwavelet(k,i,j,m,fpeak) = 0;
%                     end
%                 end
%
%                 % pwave = squeeze(mean(pwavelet,1));
%                 % pwave = pwavelet(any(pwavelet,2),:);
%                 pwave = squeeze(pwavelet(k,i,j,m,:))';
%
%                 FoI1 = 42; %frequency of interest(center of integral)
%                 df1 = 2;   %intergral range
%                 peak_interval1 = find(f10>=find_ind(f10, FoI1-df1) & f10<find_ind(f10, FoI1+df1));
%                 Pw(k,find(ii==i),j,m,1) = trapz(pwave(peak_interval1));
%
%                 FoI2 = 36; %frequency of interest(center of integral)
%                 df2 = 2;   %intergral range
%                 peak_interval2 = find(f10>=find_ind(f10, FoI2-df2) & f10<find_ind(f10, FoI2+df2));
%                 Pw(k,find(ii==i),j,m,2) = trapz(pwave(peak_interval2));
%
%                 FoI3 = 6; %frequency of interest(center of integral)
%                 df3 = 2;   %intergral range
%                 peak_interval3 = find(f10>=find_ind(f10, FoI3-df3) & f10<find_ind(f10, FoI3+df3));
%                 Pw(k,find(ii==i),j,m,3) = trapz(pwave(peak_interval3));
%
%                 FoI4 = 84; %frequency of interest(center of integral)
%                 df4 = 2;   %intergral range
%                 peak_interval4 = find(f10>=find_ind(f10, FoI4-df4) & f10<find_ind(f10, FoI4+df4));
%                 Pw(k,find(ii==i),j,m,4) = trapz(pwave(peak_interval4));
%
%                 % end
%
%                 % figure;
%                 % ax  = subplot(5,3,k);
%                 % title(['Sound # ', num2str(k)]); hold on
%                 % % for i=[1,4:61]
%                 % % for i= i
%                 % plot(1:length(pwave),pwave,'LineWidth',0.5,'color','g'); hold on
%                 % drawnow
%                 % % end
%                 %
%                 % % xlim([1 100])
%                 % xlabel('Frequency (Hz)')
%                 % ylabel('Wavelet peak PSD')
%                 % % drawnow
%             end
%         end
%     end
%         % plot(1:size(pwavelet,5),squeeze(mean(mean(pwavelet(k,i,:,:,:),4),3)), 'LineWidth',1,'color','k'); zoom xon
%         % drawnow
% end
%
% % ax2 = subplot(5,3,[14,15]);
% figure;
% ax1 = subplot(4,1,1);
% title('42 Hz'); hold on
% imagesc(squeeze(mean(mean(mean(Pw(:,:,:,:,1),4),3),2))') %for 42 Hz
% colormap gray
% colorbar
% ax2 = subplot(4,1,2);
% title('84 Hz'); hold on
% imagesc(squeeze(mean(mean(mean(Pw(:,:,:,:,4),4),3),2))') %for 42 Hz
% colormap gray
% colorbar
% ax3 = subplot(4,1,3);
% title('36 Hz'); hold on
% imagesc(squeeze(mean(mean(mean(Pw(:,:,:,:,2),4),3),2))') %for 42 Hz
% colormap gray
% colorbar
% ax4 = subplot(4,1,4);
% title('6 Hz'); hold on
% imagesc(squeeze(mean(mean(mean(Pw(:,:,:,:,3),4),3),2))') %for 42 Hz
% colormap gray
% colorbar
%
%
% %%
% PPdrive = [];
% for k =1:13
%     power_drive(k,:) = reshape(Pw(k,:,:,:,1), 1,[]);
%     % power_drive(k,:) = nonzeros(power_drive(k,:));
%     PPdrive = [PPdrive; power_drive(k,:)];
% end
%
% g1 = repmat({'S1'},size(power_drive,2),1);
% g2 = repmat({'S2'},size(power_drive,2),1);
% g3 = repmat({'S3'},size(power_drive,2),1);
% g4 = repmat({'S4'},size(power_drive,2),1);
% g5 = repmat({'S5'},size(power_drive,2),1);
% g6 = repmat({'S6'},size(power_drive,2),1);
% g7 = repmat({'S7'},size(power_drive,2),1);
% g8 = repmat({'S8'},size(power_drive,2),1);
% g9 = repmat({'S9'},size(power_drive,2),1);
% g10 = repmat({'S10'},size(power_drive,2),1);
% g11 = repmat({'S11'},size(power_drive,2),1);
% g12 = repmat({'S12'},size(power_drive,2),1);
% g13 = repmat({'S13'},size(power_drive,2),1);
%
% g = [g1; g2; g3; g4; g5; g6; g7; g8; g9; g10; g11; g12; g13];
%
% xl=1:13;
% % xr=[1.25,3.25,5.25,7.25,9.25,11.25,13.25];
% figure; %('units','normalized','outerposition',[0 0 1 1]);
% title('wavelet power distributions at the main drive (42 Hz) during different sounds'); hold on
% bx1 = boxplot(PPdrive,g,...
%             'OutlierSize',8,'widths',.25, 'Positions',xl,'OutlierSize',4); %,'Notch','on')%,'PlotStyle','compact');
% % hold on;
% % for k=1:13
% %     if hd(k)==1
% %         scatter(k, 0, 'filled', 'k'); hold on
% %     end
% % end
% ylabel('Power (\muV^2)')
% % ylim([0 0.3])
% hold on
% for k=1:13
%     plot(xl(k), mean(nonzeros(power_drive(k,:))),'dr','LineWidth',1); hold on
% end
% set(gca,'Xtick',1:1:15,'FontWeight','bold','FontSize',12); %,'LineWidth',1)
% set(bx1,'LineWidth',1)
% % legend({'Rest mean','Read mean'})
% %%
%
% % %morlet transform
% % wvl = morlet_wavelet(y{5}(:,2)',srate(5),fpeak);
% % rwvl=squeeze(real(wvl(1,1,:)));
% % rwvl=rwvl(~isnan(rwvl));
% % rwvl=zscore(rwvl);
% % [burst_envelope,ylo]=envelope(rwvl);
% % [p0,f0]=pwelch(burst_envelope,1*srate(5),srate(5)/2,[],srate(5));
% % figure; plot(f0,p0); zoom xon
%
% %%
% % %Spectrogram
% % params.Fs=Fs;
% % params.fpass=[0 100];
% % params.tapers=[20 39];
% % params.trialave=1;
% % p=0.05;
% % params.err=[1 p];
% % params.pad=0;
% % movingwin=[5 0.05];
% %
% %
% %
% % figure('units','normalized','outerposition',[0 0 1 1]);
% % for k=1:13
% %     [S0,t,f]=mtspecgramc(y{k}(:,2),movingwin,params);
% %     cax(k) = subplot(7,2,k);
% %     plot_matrix(S0,t,f); colorbar;    %xlim([2 100])
% %     ylabel(['S ',num2str(k)])
% %     zoom xon
% %     set(gca, 'FontWeight', 'bold')
% % end
%
%
% %%
% % %cross-coherence between a selected trial-channel and the stimulus
% % k = 1; i = 28; j = 3;
% % data1 = F_good_segments{1,k,j}(i,:);
% % [C,phi,S12,S1,S2,f,confC,phistd] = coherencyc(y(1:size(data1,2),2), data1', params);
% % figure; plot_vector(C,f,'n'); hold on; plot(confC*ones(1,100),'LineWidth',1)
% % figure; plot_vector(S2,f,'n');
% %
% % %phase locking value between a selcted trial-channel and the stimulus
% % k = 1; i = 28; j = 3;
% % data1 = F_good_segments{1,k,j}(i,:);
% % yd = downsample(y,9);
% % data2 = yd(:,2)';
% % phi1 = angle(hilbert(data1));
% % phi2 = angle(hilbert(data2(1:size(data1,2))));
% % deltaphi = phi1 - phi2;
% % PLV = abs(sum(exp(1j*deltaphi)))/length(deltaphi);
%
%
% %%%Make a linear combination of the sounds
% % alpha = .1;
% % beta = 1-alpha;
% % cocktail42 = beta*y{10} + alpha*y{1};
% % audiowrite('Cocktail42a.wav', cocktail42, srate(1));
% %     [p0,f0]=pwelch(cocktail42(:,2),1*srate(k),srate(k)/2,[],srate(k));
% %     figure;
% %     semilogy(f0,p0, 'LineWidth',1);
% % % plot(y{k}(:,2))
% %     xlim([2 100])
% %     zoom xon
% %
% %     figure;
% %     plot(cocktail42(:,2)); zoom xon
