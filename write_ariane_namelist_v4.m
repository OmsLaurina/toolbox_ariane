function write_ariane_namelist_v4(name_curr,varargin)
%% WRITE_ARIANE_NAMELIST: writes the namelist file used by Ariane (automatically generated within advection_ariane)
%
% write_ariane_namelist(name_curr,varargin)
%
% Varargin inputs:
% 'dt' 				time step for calculation, in days (required)
% 'nb_advec' 	number of days to run the advection (required)
% 'dtcurr'			current time step, in days (required)
% 'itime_curr'		beginning and end current indices (required)
% 'backward'		backward calculation (forward by default)
%
% For instance (add 'backward' for backward calculation):
% write_ariane_namelist(name_curr,'dt',0.2,'nb_advec',60,'dtcurr',1,'itime_curr',[1 60])
%
% Author: Laurina Oms (Adapted from Monique Messié)

dir_ariane_global = 'ariane_workplace/outputs/';

[arg,flag]=read_varargin(varargin,{'dt',[],'nb_advec',[],'dtcurr',[],'itime_curr',[]},{'backward'});
if isempty(arg.dt), error('Need to provide dt'), end
if isempty(arg.nb_advec), error('Need to provide nb_advec'), end
if isempty(arg.dtcurr), error('Need to provide dtcurr'), end
if isempty(arg.itime_curr), error('Need to provide itime_curr'), end
if flag.backward, forback='backward'; else, forback='forward'; end

% getting grid size
infocurr=ncinfo([dir_ariane_global,'meshmask_',name_curr,'.nc'],'xt');
gridsize=infocurr.Size;

ncfile = [dir_ariane_global,'meshmask_',name_curr,'.nc'];

% namelist file
filename=[dir_ariane_global,'namelist'];
fid=fopen(filename,'w');

fprintf(fid,'&ARIANE\n');
fprintf(fid,'	key_alltracers =.FALSE.,\n');
fprintf(fid,'	key_sequential =.TRUE.,\n');
fprintf(fid,'	key_ascii_outputs =.TRUE.,\n');
fprintf(fid,'	mode =''qualitative'',\n');
fprintf(fid,['	forback =''',forback ,''',\n']);
fprintf(fid,'	bin =''nobin'',\n');
fprintf(fid,'	init_final =''init'',\n');
fprintf(fid,'	nmax =300000,\n');						% max number of particles
fprintf(fid,'	tunit =86400.,\n');						% time unit = daily (works with matlab time)
fprintf(fid,['	ntfic =', num2str(30), ',\n']);	        % currents time resolution
fprintf(fid,'	key_computesigma =.TRUE.,\n');
fprintf(fid,'	zsigma =2000.,\n');
fprintf(fid,'/\n');

fprintf(fid,'&SEQUENTIAL\n');
fprintf(fid,'	maxcycles =1,\n');
fprintf(fid,'/\n');

fprintf(fid,'&QUALITATIVE\n');
fprintf(fid,['	delta_t =',num2str(round(86400*arg.dt)),'.,\n']);
fprintf(fid,'	frequency =30,\n');	
fprintf(fid,['	nb_output =',num2str(arg.nb_advec/arg.dt),',\n']);
fprintf(fid,'	key_region =.FALSE.,\n');
fprintf(fid,'/\n');

fprintf(fid,'&OPAPARAM\n');
fprintf(fid,['	imt =',num2str(gridsize(1)),'\n']);
fprintf(fid,['	jmt =',num2str(gridsize(2)),',\n']);
fprintf(fid,['	kmt =', num2str(length(ncread(ncfile,'zt'))), ',\n']);
fprintf(fid,['	lmt =',num2str(arg.nb_advec),',\n']);
fprintf(fid,'	key_periodic =.FALSE.,\n');
fprintf(fid,'	key_jfold =.TRUE.,\n');
fprintf(fid,'	key_computew =.TRUE.,\n');
fprintf(fid,'	key_partialsteps =.FALSE.,\n');
fprintf(fid,'/\n');

fprintf(fid,'&ZONALCRT\n');
fprintf(fid,['	c_dir_zo =''./'',\n']);
fprintf(fid,['	c_prefix_zo =''',name_curr,'_'',\n']);
fprintf(fid,['	ind0_zo =',num2str(arg.itime_curr(1)),',\n']);
fprintf(fid,['	indn_zo =',num2str(arg.itime_curr(2)),',\n']);
fprintf(fid,'	maxsize_zo =6,\n');								% time stamps in currents name (here 7 b/c 0000001)
fprintf(fid,'	c_suffix_zo =''.nc'',\n');
fprintf(fid,'	nc_var_zo =''u'',\n');
fprintf(fid,'	nc_var_eivu =''NONE'',\n');
fprintf(fid,'	nc_att_mask_zo =''NONE'',\n');
fprintf(fid,'/\n');

fprintf(fid,'&MERIDCRT\n');
fprintf(fid,['	c_dir_me =''./'',\n']);
fprintf(fid,['	c_prefix_me =''',name_curr,'_'',\n']);
fprintf(fid,['	ind0_me =',num2str(arg.itime_curr(1)),',\n']);
fprintf(fid,['	indn_me =',num2str(arg.itime_curr(2)),',\n']);
fprintf(fid,'	maxsize_me =6,\n');
fprintf(fid,'	c_suffix_me =''.nc'',\n');
fprintf(fid,'	nc_var_me =''v'',\n');
fprintf(fid,'	nc_var_eivv =''NONE'',\n');
fprintf(fid,'	nc_att_mask_me =''NONE'',\n');
fprintf(fid,'/\n');

fprintf(fid,'&VERTICRT\n');
fprintf(fid,['	c_dir_ve =''./'',\n']);
fprintf(fid,['	c_prefix_ve =''',name_curr,'_'',\n']);
fprintf(fid,['	ind0_ve =',num2str(arg.itime_curr(1)),',\n']);
fprintf(fid,['	indn_ve =',num2str(arg.itime_curr(2)),',\n']);
fprintf(fid,'	maxsize_ve =6,\n');
fprintf(fid,'	c_suffix_ve =''.nc'',\n');
fprintf(fid,'	nc_var_ve =''w'',\n');
fprintf(fid,'	nc_var_eivw =''NONE'',\n');
fprintf(fid,'	nc_att_mask_ve =''NONE'',\n');
fprintf(fid,'/\n');

fprintf(fid,'&MESH\n');
fprintf(fid,['	dir_mesh =''./'',\n']);
fprintf(fid,['	fn_mesh =''meshmask_',name_curr,'.nc'',\n']);
fprintf(fid,'	nc_var_xx_tt =''xt'',\n');
fprintf(fid,'	nc_var_xx_uu =''xu'',\n');
fprintf(fid,'	nc_var_yy_tt =''yt'',\n');
fprintf(fid,'	nc_var_yy_vv =''yv'',\n');
fprintf(fid,'	nc_var_zz_ww =''zw'',\n');
fprintf(fid,'	nc_var_e2u =''e2u'',\n');
fprintf(fid,'	nc_var_e1v =''e1v'',\n');
fprintf(fid,'	nc_var_e1t =''e1t'',\n');
fprintf(fid,'	nc_var_e2t =''e2t'',\n');
fprintf(fid,'	nc_var_e3t =''e3t'',\n');
fprintf(fid,'	nc_var_tmask =''tmask'',\n');
fprintf(fid,'	nc_mask_val =0.,\n');
fprintf(fid,'/\n');

fclose(fid);

return
