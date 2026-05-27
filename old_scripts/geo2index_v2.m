function pos_ijk = geo2index_v2(pos_xyz, meshmask)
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

%% -------------------- LOAD GRID -------------------- %%

xu = squeeze(ncread(meshmask,'xu')); % glamu (nx, ny, nt)
yv = squeeze(ncread(meshmask,'yv')); % gphiv (nx, ny, nt)
zw = squeeze(ncread(meshmask,'zw')); % gdepw 1D (nz, nt)

tmask = ncread(meshmask,'tmask2');
tmask2D = squeeze(tmask(:,:,1));

zw = -abs(zw);

[nx, ny] = size(xu);
disp(size(xu))
disp(size(yv))

%% -------------------- READ INPUT & CREATE OUTPUT -------------------- %%

lon = pos_xyz(:,1);
lat = pos_xyz(:,2);
dep = -abs(pos_xyz(:,3));

N = size(pos_xyz,1);

fi = nan(N,1);
fj = nan(N,1);
fk = nan(N,1);

%% ===================================================================== %%
%% LOOP
%% ===================================================================== %%
for n = 1:N

    %% =========================================================
    %% 1) LONGITUDE
    %% =========================================================

    [~, ind_lon] = min(abs(xu(:) - lon(n)));
    ii = mod(ind_lon-1, nx) + 1;
    jj = floor((ind_lon-1)/nx) + 1;

    ii0 = ii; jj0 = jj;

    if (xu(ii,jj) < lon(n)) && (ii < nx)

        fi_tmp = ii + (lon(n) - xu(ii,jj)) / ...
                       (xu(ii+1,jj) - xu(ii,jj));

    elseif (xu(ii,jj) > lon(n)) && (ii > 1)

        fi_tmp = ii - (lon(n) - xu(ii,jj)) / ...
                       (xu(ii-1,jj) - xu(ii,jj));

    else
        fi_tmp = ii;
    end

    %% =========================================================
    %% 2) LATITUDE
    %% =========================================================

    [~, ind_lat] = min(abs(yv(:) - lat(n)));
    jj = mod(ind_lat-1, ny) + 1;
    ii = floor((ind_lat-1)/ny) + 1;

    if (yv(ii,jj) < lat(n)) && (jj < ny)

        fj_tmp = jj + (lat(n) - yv(ii,jj)) / ...
                       (yv(ii,jj+1) - yv(ii,jj));

    elseif (yv(ii,jj) > lat(n)) && (jj > 1)

        fj_tmp = jj - (lat(n) - yv(ii,jj)) / ...
                       (yv(ii,jj-1) - yv(ii,jj));

    else
        fj_tmp = jj;
    end


    %% =========================================================
    %% 3) LAND MASK
    %% =========================================================

    if tmask2D(ii0,jj0) < 1
        continue
    end

    fi(n) = fi_tmp;
    fj(n) = fj_tmp;

    %% =========================================================
    %% 4) DEPTH
    %% =========================================================

    zz = zw(:);

    [~, kk] = min(abs(zz - dep(n)));

    if (kk > 1) && (zz(kk) < dep(n))

        fk(n) = kk - (dep(n) - zz(kk)) / (zz(kk-1) - zz(kk));

    elseif (kk < length(zz))

        fk(n) = kk + (dep(n) - zz(kk)) / (zz(kk+1) - zz(kk));

    else
        fk(n) = kk;
    end

end

%% -------------------- OUTPUT -------------------- %%
pos_ijk = [fi fj fk];


% %%%  PLOT
% figure
% 
% pcolor(tmask2D')
% shading flat
% hold on
% 
% plot(round(fi),round(fj),'r.')
% 
% xlabel('i')
% ylabel('j')

end

