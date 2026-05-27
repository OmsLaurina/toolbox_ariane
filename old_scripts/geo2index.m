function pos_ijk = geo2index(pos_xyz, meshmask)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Convert geographic coordinates to Ariane indices
%% Method : find the fractional positions of the particle in the grid cell
%% final index = index + local fractional position
%% INPUTS:
%%   pos_xyz  : [N x 3]
%%              columns = [lon lat depth]
%%
%%   meshmask : NEMO meshmask file containing:
%%                - glamu
%%                - gphiv
%%                - gdepw
%%
%% OUTPUT:
%%   pos_ijk  : [N x 3]
%%              columns = [fi fj fk]
%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% -------------------- Read meshmask -------------------- %%

xu = squeeze(ncread(meshmask,'xu')); %xu corresond a glamu
yv = squeeze(ncread(meshmask,'yv')); %yv correspond a gphiv
zw = squeeze(ncread(meshmask,'zw')); %zw corresponda gdephw_1d
tmask = ncread(meshmask,'tmask2');
tmask2D = squeeze(tmask(:,:,1));

% keep 2D horizontal fields
if ndims(xu)==3
    xu = squeeze(xu(:,:,1));
end

if ndims(yv)==3
    yv = squeeze(yv(:,:,1));
end

zw = -abs(zw);

[nx,ny] = size(xu);

%% -------------------- Input positions -------------------- %%

lon = pos_xyz(:,1);
lat = pos_xyz(:,2);
dep = -abs(pos_xyz(:,3));

N = size(pos_xyz,1);

fi = nan(N,1);
fj = nan(N,1);
fk = nan(N,1);

%% ===================================================================== %%
%% Loop on particles
%% ===================================================================== %%

for n = 1:N

    %% ----------------------------------------------------------------- %%
    %% fi
    %% ----------------------------------------------------------------- %%

    % 1. Closest positions
    [~,ind] = min(abs(xu(:)-lon(n)));

    % 2. Find indexes
    [ii,jj] = ind2sub(size(xu),ind);

    if tmask2D(ii,jj) < 1
        continue
    end

    % 3. Fractional position of the particle in the grid cell
    % Point position at right or left or exact same place ?

    %right
    if (xu(ii,jj) < lon(n)) && (ii < nx) 

        fi(n) = ii + ...
            (lon(n)-xu(ii,jj)) / ...
            (xu(ii+1,jj)-xu(ii,jj));

    %left
    elseif (xu(ii,jj) > lon(n)) && (ii > 1)

        fi(n) = ii - ...
            (lon(n)-xu(ii,jj)) / ...
            (xu(ii-1,jj)-xu(ii,jj));

    else

        fi(n) = ii;

    end

    %% ----------------------------------------------------------------- %%
    %% fj
    %% ----------------------------------------------------------------- %%

    [~,ind] = min(abs(yv(:)-lat(n)));

    [ii,jj] = ind2sub(size(yv),ind);

    if tmask2D(ii,jj) < 1
        continue
    end

    if (yv(ii,jj) < lat(n)) && (jj < ny)

        fj(n) = jj + ...
            (lat(n)-yv(ii,jj)) / ...
            (yv(ii,jj+1)-yv(ii,jj));

    elseif (yv(ii,jj) > lat(n)) && (jj > 1)

        fj(n) = jj - ...
            (lat(n)-yv(ii,jj)) / ...
            (yv(ii,jj-1)-yv(ii,jj));

    else

        fj(n) = jj;

    end
  
    %% ----------------------------------------------------------------- %%
    %% fk
    %% ----------------------------------------------------------------- %%

    [~,kk] = min(abs(zw - dep(n)));

    if (zw(kk) < dep(n)) && (kk > 1)

        fk(n) = kk - ...
            (dep(n)-zw(kk)) / ...
            (zw(kk-1)-zw(kk));

    elseif (zw(kk) > dep(n)) && (kk < length(zw))

        fk(n) = kk + ...
            (dep(n)-zw(kk)) / ...
            (zw(kk+1)-zw(kk));

    else

        fk(n) = kk;

    end

end

%% -------------------- Output -------------------- %%

pos_ijk = [fi fj fk];

end