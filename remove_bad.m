function [Fclean, Sclean, valid] = remove_bad(F,Events,Fs, S, srate)

valid = ones(size(F,2),1,'logical');
valid_S = ones(size(S,2),1,'logical');

% when the whole section is bad the size of events is 1x1
if size(Events,2)==1
    Fclean = [];
    Sclean = [];
    return
end

% look for bad rows in Events
ii=0;
index_bad = [];
for i=1:size(Events,2)
    stringE = Events(i).label;
    bad1 = strfind(stringE,'bad');
    bad1 = ~isempty(bad1);
    bad2 = strfind(stringE,'1-7Hz');
    bad2 = ~isempty(bad2);
    bad3 = strfind(stringE,'BAD');
    bad3 = ~isempty(bad3);
    bad4 = strfind(stringE,'40-240Hz');
    bad4 = ~isempty(bad4);
    bad = bad1 || bad2 || bad3 || bad4;
    if(bad)
        ii=ii+1;
        index_bad(ii) = i;
    end
end
if(isempty(index_bad))
    Fclean = F;
    Sclean = S;
    return;
end


for i=1:length(index_bad)
    times{i} = Events(index_bad(i)).times;%time is a vector MxN.the first index indicates the start and end(m=1 start m=2 end)
                                 % second index N is the number of chunks
                                 % that are invalid
end


for i=1:size(times,2)
    for j=1:size(times{i},2)%for every chunk

        tt = times{i};
        start_time = tt(1,j);
        end_time = tt(2,j);
        dt = 1.0/Fs;
        dts = 1.0/srate;
        index_start = round(start_time/dt);
        index_start_S = round(start_time/dts);
        index_start = max(1,index_start);
        index_start_S = max(1,index_start_S);
        index_end = round(end_time/dt);
        index_end_S = round(end_time/dts);
        index_end = min(length(valid),index_end);
        index_end_S = min(length(valid_S),index_end_S);
        % check for valid index
        valid(index_start:index_end) = 0;
        valid_S(index_start_S:index_end_S) = 0;
    end
end


Fclean = F(:,valid);
Sclean = S(:,valid_S);