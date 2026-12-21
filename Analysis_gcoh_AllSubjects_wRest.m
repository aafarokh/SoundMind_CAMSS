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
    'SM231','SM232','SM233','SM234'}; %add new subjects to the end of this

%experiment settings
number_of_sounds = 13;
number_of_trials = 5;
number_of_subjects = length(subject_vector);
number_of_channels = 64;

for sn = 6 %1:number_of_subjects % 14 %[1:13,15:22,24:25,27:34] %exclude 14, 23 , 26 for now, until fix it
    subject = subject_vector{sn};
    disp(subject)
    %Filepath
    filepath = ['/Users/amirali/Desktop/brainstorm_db/Healthy_55_75/data/',subject,'/'];
    filepath_save = ['/Users/amirali/Desktop/UCC Work/55-75_Healthy/',subject,'/'];
    if ~exist([filepath_save,'Results_w_Rest'],'dir') %check if a folder exist to save the results
        mkdir([filepath_save,'Results_w_Rest'])
    end
    savepath = [filepath_save,'Results_w_Rest/'];

    directorypath_save = '/Users/amirali/Desktop/UCC Work/55-75_Healthy/';
    if ~exist([directorypath_save,'All_w_Rest'],'dir') %check if a folder exist to save the results
        mkdir([directorypath_save,'All_w_Rest'])
    end
    savepath3 = [directorypath_save,'All_w_Rest/'];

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
    for k=4 %1:number_of_sounds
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

        if ~isempty(Events)
            xs = []; sratex = 1;
            [F_clean, S_clean, val]= remove_bad(F_appended{k},Events,Fs,xs', sratex);
            F_good_segments{k} = F_clean;
            % S_good_segments{1,k} = S_clean;
            valid{1,k} = val;
        end
        % F_good_segments{k} = F_appended{k};
    end

    %load baseline (resting state @ pre stimulation)
    k=number_of_sounds+1;
    j=1;
    load([filepath,subject,'_rest1_bl_band_notch/data_block001.mat'])
    if ~isempty(Events)
        [F_clean, S_clean, val]= remove_bad(F,Events,Fs,xs', sratex);
        F_good_segments{1,k} = F_clean;
        valid{1,k} = val;
    end
    F_all{k,j} = F_clean;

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

    % F_good_segments(cellfun(@isempty,F_good_segments)) = {NaN}; %convert empty elements of the cell to NaNs for later

    % Epoching and frequency following response (FFR)
    %% Epoching method
    fc_low = 30; %highpass filter cut off frequency
    fc_high = 200;
    [b,a] = butter(5, fc_low/(Fs/2), 'high'); %bandpass filter desing
    for k =1:number_of_sounds+1
        % for j=1:number_of_trials
        F_all_filt{k} = filtfilt(b, a, F_good_segments{k}');
        F_all_filt{k} = F_all_filt{k}';
        % end
    end

    k = number_of_sounds+1; %choose the resting state
    window = 1*Fs; %1 second window of the epoch
    % epoch_num = round(length(F_all_filt{k})/window);
    epoch_num = 80; %don't choose the whole period of the signal as the rest and task states are different in length
    

    F_rest_epoched = zeros(number_of_channels,5000,epoch_num);
    valid_all = zeros(5000,epoch_num);

    for epoch = 1:epoch_num
        n = epoch - 1;
        if (n+1)*window<length(F_all_filt{k})
            F_rest_epoched(:,:,epoch) = F_all_filt{k}(:,(n*window)+1:(n+1)*window);
            valid_all(:,epoch) = valid{k}((n*window)+1:(n+1)*window);
        end
    end
    good_epochs = all(valid_all);
    F_rest_epoched = F_rest_epoched(:,:,good_epochs);

    F_rest_epoched_mean = mean(F_rest_epoched,3);
    
    %repeat for all sounds
    stimfreq = 42;
    for k = 1:number_of_sounds %sound number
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

            mur(i) = mean(F_rest_epoched_mean(i,:));
            stdr(i) = std(F_rest_epoched_mean(i,:));
        end

        %Global coherence
        for i = [1, 11, 15, 16, 17, 21, 22, 25] %for channels Cz, C3, C4, Pz, P3, P4, P7, P8
            for j = [1, 11, 15, 16, 17, 21, 22, 25]
                if i~=j
                   [cxy(:,i), ff(:,i)] = mscohere((F_all_epoched_mean(i,:)-mu(i))/stdp(i), (F_all_epoched_mean(j,:)-mu(j))/stdp(j),hamming(window/4),[],[],Fs); 
                   [cxy_r(:,i), ff_r(:,i)] = mscohere((F_rest_epoched_mean(i,:)-mur(i))/stdr(i), (F_rest_epoched_mean(j,:)-mur(j))/stdr(j),hamming(window/4),[],[],Fs);
                   % figure; plot(ff(:,i), cxy(:,i)); xlim([0 200])
                end
            end
        end
        cxy = cxy(:,any(cxy));
        cxy_mean(:,1+k,sn) = mean(cxy,2);
        cxy_r = cxy_r(:,any(cxy_r));
        cxy_mean(:,1,sn) = mean(cxy_r,2);
        % figure; plot(ff(:,i), cxy_mean(:,1)); hold on
        %         plot(ff_r(:,i), cxy_mean(:,1+k)); xlim([0 200]); ylim([0 1])
        % legend({'Rest',['k = ',num2str(k)]})

        fqf = ff(1,i):0.2:ff(end,i); %interpolate the data becuase there is not enough points in the spectral space
        cxyf =interp1(ff(:,i),cxy_mean(:,1+k,sn),fqf);
        cxyf_ind = find_ind(fqf, stimfreq);
        g_coh(1+k,sn) = cxyf(cxyf_ind);

        fqfr = ff_r(1,i):0.2:ff_r(end,i); %interpolate the data becuase there is not enough points in the spectral space
        cxyfr =interp1(ff_r(:,i),cxy_mean(:,1,sn),fqfr);
        cxyfr_ind = find_ind(fqfr, stimfreq);
        g_coh(1,sn) = cxyfr(cxyfr_ind);

    end
end

%write coherence values in an excel file
writematrix(g_coh',[savepath3,'GlobalCoherence_S1-S13_wRest_All.xls'],'Range','A2')
writecell({'Rest','S1','S2','S3','S4','S5','S6','S7','S8','S9','S10','S11','S12','S13'},...
            [savepath3,'GlobalCoherence_S1-S13_wRest_All.xls'],'Range','A1:N1')

%plot the coherences overall
cxy_mean_all = mean(cxy_mean,3); %take the mean over all subjects

figabc = figure; title('Global Coherence'); hold on
for k = 1:number_of_sounds+1
    plot(ff(:,1),cxy_mean_all(:,k)); hold on
end
xlim([0 200])
ylim([ 0 1])
xlabel('Frequency (Hz)')
ylabel('Coherence')
zoom xon
legend({'Rest','k=1','k=2','k=3','k=4','k=5','k=6','k=7','k=8','k=9','k=10','k=11','k=12','k=13'})
saveas(figabc,[savepath3,'global_coherence_all_w_rest.jpg']);
saveas(figabc,[savepath3,'global_coherence_all_w_rest.svg']);
saveas(figabc,[savepath3,'global_coherence_all_w_rest.fig']);

toc

%% STATS

% %%stats
% [h56, pval56] = ttest2(powers_matrix(:,5),powers_matrix(:,6));
% [h57, pval57] = ttest2(powers_matrix(:,5),powers_matrix(:,7));
% [h67, pval67] = ttest2(powers_matrix(:,6),powers_matrix(:,7));
% 
% [h810, pval810] = ttest2(powers_matrix(:,8),powers_matrix(:,10));
% [h89, pval89] = ttest2(powers_matrix(:,8),powers_matrix(:,9));
% [h910, pval910] = ttest2(powers_matrix(:,9),powers_matrix(:,10));
% 
% [h1112, pval1112] = ttest2(powers_matrix(:,11),powers_matrix(:,12));
% [h1113, pval1113] = ttest2(powers_matrix(:,11),powers_matrix(:,13));
% [h1213, pval1213] = ttest2(powers_matrix(:,12),powers_matrix(:,13));

g_coh_t = g_coh';
mean_g_coh_t = mean(g_coh_t,1);

%normality test
for k=1:number_of_sounds+1
    p_normality(k) = kstest(g_coh_t(:,k));
end
%perform Kruskal-Wallis test
for k=1:number_of_sounds+1
    for j=1:number_of_sounds+1
        xy = [g_coh_t(:,k),g_coh_t(:,j)];
        p_kw(j,k) = kruskalwallis(xy,[],'off');
    end
end

P_rest = g_coh_t(:,1);
P_tone = [g_coh_t(:,2);g_coh_t(:,3)];
P_wn = [g_coh_t(:,4);g_coh_t(:,5)];
P_bus=[g_coh_t(:,6);g_coh_t(:,7);g_coh_t(:,8)];
P_cocktail=[g_coh_t(:,9);g_coh_t(:,10);g_coh_t(:,11)];
P_street=[g_coh_t(:,12);g_coh_t(:,13);g_coh_t(:,14)];
g0 = repmat({'Rest'},size(g_coh_t,1),1);
g1 = repmat({'42 Hz'},size(g_coh_t,1),1);
g2 = repmat({'42*6 Hz'},size(g_coh_t,1),1);
g3 = repmat({'White noise*42'},size(g_coh_t,1),1);
g4 = repmat({'White noise*42*6'},size(g_coh_t,1),1);
g5 = repmat({'Bus*42'},size(g_coh_t,1),1);
g6 = repmat({'Bus*42*6'},size(g_coh_t,1),1);
g7 = repmat({'Bus sham'},size(g_coh_t,1),1);
g8 = repmat({'Cocktail*42'},size(g_coh_t,1),1);
g9 = repmat({'Cocktail*42*6'},size(g_coh_t,1),1);
g10 = repmat({'Cocktail sham'},size(g_coh_t,1),1);
g11 = repmat({'Street*42'},size(g_coh_t,1),1);
g12 = repmat({'Street*42*6'},size(g_coh_t,1),1);
g13 = repmat({'Street sham'},size(g_coh_t,1),1);
gr = g0;
gtone = [g1;g2];
gwn = [g3;g4];
gbus= [g5; g6; g7];
gcocktail = [g8; g9; g10];
gstreet  = [g11; g12; g13];
xl=[.25, .4, .55];
xh=[1.25, 1.4, 1.55];
xx = [2.25, 2.4, 2.55];
figzz=figure; title('Global coherence at 42 Hz'); hold on
bx1=boxplot(P_bus,gbus,'OutlierSize',4,'widths',.05, 'Positions',xl); %,'Notch','on')%,'PlotStyle','compact'); hold on;
hold on
bx2=boxplot(P_cocktail,gcocktail,'OutlierSize',4,'widths',.05, 'Positions',xh); %,'Notch','on')%,'PlotStyle','compact'); hold on;
hold on
bx3=boxplot(P_street,gstreet,'OutlierSize',4,'widths',.05, 'Positions',xx);
ylabel('Coherence')
%                     axs =axes; axs.XTick=1:2:19;
% ylim([10 30])
xlim([0 2.8])
xticks([.25, .4, .55, 1.25, 1.4, 1.55, 2.25, 2.4, 2.55])
xticklabels({'Bus*42','Bus*42*6','Bus sham','Cocktail*42','Cocktail*42*6','Cocktail sham','Street*42','Street*42*6','Street sham'})
hold on
plot(xl,mean_g_coh_t(6:8),'dm','LineWidth',1)
hold on
plot(xh,mean_g_coh_t(9:11),'dr','LineWidth',1)
hold on
plot(xx,mean_g_coh_t(12:14),'db','LineWidth',1)
% set(gca,'Xtick',1:2:9,'FontWeight','bold','FontSize',12); %,'LineWidth',1)
set(bx1,'LineWidth',1)
set(bx2,'LineWidth',1)
set(bx3,'LineWidth',1)

saveas(figzz,[savepath3,'boxplots_gcoh_bus_cocktail_street.jpg']);
saveas(figzz,[savepath3,'boxplots_gcoh_bus_cocktail_street.svg']);
saveas(figzz,[savepath3,'boxplots_gcoh_bus_cocktail_street.fig']);

xlr = .25;
xll=[1.25, 1.4];
xhh=[2.25, 2.4];
xlm=[3.25, 3.4, 3.55];
xhm=[4.25, 4.4, 4.55];
xxm = [5.25, 5.4, 5.55];
figzx=figure('WindowStyle','docked'); title('Global coherence at 42 Hz'); hold on
abx1=boxplot(P_bus,gbus,'OutlierSize',4,'widths',.05, 'Positions',xlm); %,'Notch','on')%,'PlotStyle','compact'); hold on;
hold on
abx2=boxplot(P_cocktail,gcocktail,'OutlierSize',4,'widths',.05, 'Positions',xhm); %,'Notch','on')%,'PlotStyle','compact'); hold on;
hold on
abx3=boxplot(P_street,gstreet,'OutlierSize',4,'widths',.05, 'Positions',xxm);
hold on;
abx4=boxplot(P_tone,gtone,'OutlierSize',4,'widths',.05, 'Positions',xll);
hold on;
abx5=boxplot(P_wn,gwn,'OutlierSize',4,'widths',.05, 'Positions',xhh);
hold on;
abx6=boxplot(P_rest,gr,'OutlierSize',4,'widths',.05, 'Positions',xlr);
ylabel('Coherence')
%axs =axes; axs.XTick=1:2:19;
% ylim([0 .2])
xlim([0 5.8])
xticks([xlr, xll, xhh, xlm, xhm, xxm])
xticklabels({'Rest','42 Hz tone','42*6 Hz tone','White noise*42','White noise*42*6','Bus*42','Bus*42*6','Bus sham','Cocktail*42','Cocktail*42*6','Cocktail sham','Street*42','Street*42*6','Street sham'})
hold on
plot(xlm,mean_g_coh_t(6:8),'dm','LineWidth',1)
hold on
plot(xhm,mean_g_coh_t(9:11),'dr','LineWidth',1)
hold on
plot(xxm,mean_g_coh_t(12:14),'db','LineWidth',1)
plot(xll,mean_g_coh_t(2:3),'dg','LineWidth',1)
hold on
plot(xhh,mean_g_coh_t(4:5),'dc','LineWidth',1)
hold on
plot(xlr,mean_g_coh_t(1),'dk','LineWidth',1)
hold on
% set(gca,'Xtick',1:2:9,'FontWeight','bold','FontSize',12); %,'LineWidth',1)
set(abx1,'LineWidth',1)
set(abx2,'LineWidth',1)
set(abx3,'LineWidth',1)
set(abx4,'LineWidth',1)
set(abx5,'LineWidth',1)
set(abx6,'LineWidth',1)
saveas(figzx,[savepath3,'boxplots_gcoh_all_w_rest.jpg']);
saveas(figzx,[savepath3,'boxplots_gcoh_all_w_rest.svg']);
saveas(figzx,[savepath3,'boxplots_gcoh_all_w_rest.fig']);


save analysis_gcoh_all_w_rest
