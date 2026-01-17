% Closed budget matlab 
% transform from ECCO25 summer school (Contributors: Jan-Erik Tesdal, Ryan Abernathey, Ian Fenty, and Andrew Delman)
% written by Zhangzhe Zhao (9/22/2025)
% clear all; close all; clc;

% relevant constants
rhoconst = 1029; % Seawater density (kg/m^3)
c_p = 3994; % Heat capacity (J/kg/K)
% Constants for surface heat penetration (from Table 2 of Paulson and Simpson, 1977)
R = 0.62; 
zeta1 = 0.6;
zeta2 = 20.0;

% volume
GEO_file = 'F:\科研工作\阿拉伯海暖池\Data\ECCOv4.4\Geo\GRID_GEOMETRY_ECCO_V4r4_native_llc0090.nc';
ncdisp(GEO_file)
hFacC = ncread(GEO_file,'hFacC'); % vertical open fraction of grid cell; dim(90,90,13,50)
rA =  ncread(GEO_file,'rA'); % area of lat-lon grid cell; dim(90,90,13)
rA = repmat(rA,[1,1,1,50]); % dim(90,90,13,50)
drF = ncread(GEO_file,'drF'); % distance between the upper and lower interfaces of the model grid cell; dim(50,1)
drF = repmat(reshape(drF,[1,1,1,50]),[90,90,13,1]); % dim(720,360,50)
Depth = ncread(GEO_file,'Depth');
vol = rA.*drF.*hFacC;
clear rA drF hFacC

% temperature tendency
delta_t = 24*3600; % numbers of seconds in each day
% ETAN_snapshot_path = 'F:\科研工作\阿拉伯海暖池\Data\ECCOv4.4\ETAN_snapshot_\';
% THETA_snapshot_path = 'F:\科研工作\阿拉伯海暖池\Data\ECCOv4.4\THETA_snapshot\download_theta_snapshot\data\';
% missing_date = [];
% for time = datetime(1992,1,1):datetime(2017,12,31)-1
%     yyyy = num2str(year(time)); % year
%     mm = num2str(month(time),'%02d'); % month
%     dd = num2str(day(time),'%02d'); % day
%     % SEA_SURFACE_HEIGHT_snap_1992-01-02T000000_ECCO_V4r4_native_llc0090
%     % OCEAN_TEMPERATURE_SALINITY_snap_1999-07-29T000000_ECCO_V4r4_native_llc0090
%     if isfile([ETAN_snapshot_path,'SEA_SURFACE_HEIGHT_snap_',yyyy,'-',mm,'-',dd,...
%             'T000000_ECCO_V4r4_native_llc0090.nc']) && ... % file ETAN
%             isfile([THETA_snapshot_path,'OCEAN_TEMPERATURE_SALINITY_snap_',yyyy,...
%             '-',mm,'-',dd,'T000000_ECCO_V4r4_native_llc0090.nc']) && ... % file THETA
%             isfile([ETAN_snapshot_path,'SEA_SURFACE_HEIGHT_snap_',num2str(year(time+1)),...
%             '-',num2str(month(time+1),'%02d'),'-',num2str(day(time+1),'%02d'),...
%             'T000000_ECCO_V4r4_native_llc0090.nc']) && ... % file ETAN(t+1)
%             isfile([THETA_snapshot_path,'OCEAN_TEMPERATURE_SALINITY_snap_',...
%             num2str(year(time+1)),'-',num2str(month(time+1),'%02d'),'-',...
%             num2str(day(time+1),'%02d'),'T000000_ECCO_V4r4_native_llc0090.nc']) % file THETA(t+1)
%         ETAN = ncread([ETAN_snapshot_path,'SEA_SURFACE_HEIGHT_snap_',yyyy,'-',mm,'-',dd,...
%             'T000000_ECCO_V4r4_native_llc0090.nc'],'ETAN');
%         THETA = ncread([THETA_snapshot_path,'OCEAN_TEMPERATURE_SALINITY_snap_',yyyy,...
%             '-',mm,'-',dd,'T000000_ECCO_V4r4_native_llc0090.nc'],'THETA');
%         sTHETA = THETA.*(1+ETAN./Depth);
%         ETAN_ = ncread([ETAN_snapshot_path,'SEA_SURFACE_HEIGHT_snap_',num2str(year(time+1)),...
%             '-',num2str(month(time+1),'%02d'),'-',num2str(day(time+1),'%02d'),...
%             'T000000_ECCO_V4r4_native_llc0090.nc'],'ETAN');
%         THETA_ = ncread([THETA_snapshot_path,'OCEAN_TEMPERATURE_SALINITY_snap_',...
%             num2str(year(time+1)),'-',num2str(month(time+1),'%02d'),'-',...
%             num2str(day(time+1),'%02d'),'T000000_ECCO_V4r4_native_llc0090.nc'],'THETA');
%         sTHETA_ = THETA_.*(1+ETAN_./Depth);
%         G = (sTHETA_-sTHETA)/delta_t;
%         clear ETAN THETA sTHETA ETAN_ THETA_ sTHETA_
%         save(['F:\科研工作\阿拉伯海暖池\Data\ECCOv4.4\td_\td_',yyyy,'_',mm,'_',dd,'.mat'],'G');
%         disp([yyyy,'_',mm,'_',dd,'已计算完毕'])
%     else
%         if ~isfile([ETAN_snapshot_path,'SEA_SURFACE_HEIGHT_snap_',yyyy,'-',mm,'-',dd,...
%             'T000000_ECCO_V4r4_native_llc0090.nc'])
%             missing_date = [missing_date time];
%         else
%             missing_date = [missing_date time+1];
%         end
%         time = time+1;
%         disp([yyyy,'_',mm,'_',dd,'数据不存在'])
%     end
% end
% save('F:\科研工作\阿拉伯海暖池\Data\ECCOv4.4\td_\missing_date.mat','missing_date');

% advection term
ADV_path = 'F:\科研工作\阿拉伯海暖池\Data\TEMP FLUX\';
% hFacC = ncread(GEO_file,'hFacC'); hFacW = ncread(GEO_file,'hFacW'); hFacS = ncread(GEO_file,'hFacS');
% k_isel = 1:length(Depth);
% % missing_date = [];
% for time = datetime(1992,3,28):datetime(2017,12,31)
%     % date
%     yyyy = num2str(year(time)); % year
%     mm = num2str(month(time),'%02d'); % month
%     dd = num2str(day(time),'%02d'); % day
%     if isfile([ADV_path,'TEMPFLUX_',yyyy,'_',mm,'_',dd,'.nc'])
%         ADVx_TH = ncread([ADV_path,'TEMPFLUX_',yyyy,'_',mm,'_',dd,'.nc'],'ADVx_TH').*hFacW;
%         ADVy_TH = ncread([ADV_path,'TEMPFLUX_',yyyy,'_',mm,'_',dd,'.nc'],'ADVy_TH').*hFacS;
%         ADVr_TH = ncread([ADV_path,'TEMPFLUX_',yyyy,'_',mm,'_',dd,'.nc'],'ADVr_TH').*hFacC;
%         [ADVx_diff,ADVy_diff] = diff_2d_flux_llc90(ADVx_TH,ADVy_TH);    
%         adv_hConvH = -(ADVx_diff+ADVy_diff)./vol; % horizontal advection
% 
%         i = size(ADVr_TH,1); j = size(ADVr_TH,2); tile = size(ADVr_TH,3); k_l = size(ADVr_TH,4);
%         ADVr_TH_padded = zeros(i,j,tile,k_l+1);
%         ADVr_TH_padded(:,:,:,1:k_l) = ADVr_TH;
%         adv_vConvH = diff(ADVr_TH_padded,1,4)./vol; % vertical advection
%         save(['F:\科研工作\阿拉伯海暖池\Data\ECCOv4.4\adv_\adv_',yyyy,'_',mm,'_',dd,'.mat'],'adv_hConvH','adv_vConvH');
%         disp([yyyy,'_',mm,'_',dd,'已计算完毕'])
%         clear ADVx_diff ADVy_diff adv_hConvH adv_vConvH ADVr_TH_padded
%     else
%         % missing_date = [missing_date time];
%         time = time+1;
%         disp([yyyy,'_',mm,'_',dd,'数据不存在'])
%     end
% end
% save('F:\科研工作\阿拉伯海暖池\Data\ECCOv4.4\adv_\missing_date.mat','missing_date');

% diffcusion term
% missing_date = [];
% DF_path = 'F:\科研工作\阿拉伯海暖池\Data\TEMP FLUX\'; 
% hFacC = ncread(GEO_file,'hFacC'); hFacW = ncread(GEO_file,'hFacW'); hFacS = ncread(GEO_file,'hFacS');
% for time = datetime(1992,1,1):datetime(2017,12,31)
%     % date
%     yyyy = num2str(year(time)); % year
%     mm = num2str(month(time),'%02d'); % month
%     dd = num2str(day(time),'%02d'); % day
%     if isfile([ADV_path,'TEMPFLUX_',yyyy,'_',mm,'_',dd,'.nc'])
%         DFxE_TH = ncread([ADV_path,'TEMPFLUX_',yyyy,'_',mm,'_',dd,'.nc'],'DFxE_TH').*hFacW;
%         DFyE_TH = ncread([ADV_path,'TEMPFLUX_',yyyy,'_',mm,'_',dd,'.nc'],'DFyE_TH').*hFacS;
%         DFrE_TH = ncread([ADV_path,'TEMPFLUX_',yyyy,'_',mm,'_',dd,'.nc'],'DFrE_TH').*hFacC;
%         DFrI_TH = ncread([ADV_path,'TEMPFLUX_',yyyy,'_',mm,'_',dd,'.nc'],'DFrI_TH').*hFacC;
%         [DFxE_diff,DFyE_diff] = diff_2d_flux_llc90(DFxE_TH,DFyE_TH);    
%         dif_hConvH = -(DFxE_diff+DFyE_diff); % horizontal diffusion
% 
%         i = size(DFrE_TH,1); j = size(DFrE_TH,2); tile = size(DFrE_TH,3); k_l = size(DFrE_TH,4);
%         DFrE_TH_padded = zeros(i,j,tile,k_l+1);
%         DFrE_TH_padded(:,:,:,1:k_l) = DFrE_TH;
%         DFrI_TH_padded = zeros(i,j,tile,k_l+1);
%         DFrI_TH_padded(:,:,:,1:k_l) = DFrI_TH;
%         dif_vConvH = diff(DFrI_TH_padded+DFrE_TH_padded,1,4); % vertical advection
%         G_diffusion = (dif_hConvH+dif_vConvH)./vol;
%         save(['F:\科研工作\阿拉伯海暖池\Data\ECCOv4.4\dif_\dif_',yyyy,'_',mm,'_',dd,'.mat'],'G_diffusion');
%         disp([yyyy,'_',mm,'_',dd,'已计算完毕'])
%         clear DFxE_diff DFyE_diff dif_hConvH dif_vConvH DFrE_TH_padded DFrI_TH_padded G_diffusion
%     else
%         missing_date = [missing_date time];
%         time = time+1;
%         disp([yyyy,'_',mm,'_',dd,'数据不存在'])
%     end    
% end
% save('F:\科研工作\阿拉伯海暖池\Data\ECCOv4.4\dif_\missing_date.mat','missing_date');

% Surface flux forcing
hFacC = ncread(GEO_file,'hFacC'); hFacW = ncread(GEO_file,'hFacW'); hFacS = ncread(GEO_file,'hFacS');
Z = ncread(GEO_file,'Z');
Zp1 =  ncread(GEO_file,'Zp1'); RF = [Zp1(1:end-1);nan];
q1 = R .* exp( (1./zeta1) .* RF(1:end-1) ) + (1 - R) .* exp( (1./zeta2) .* RF(1:end-1) );
q2 = R .* exp( (1./zeta1) .* RF(2:end)) + (1 - R) .* exp( (1./zeta2) .* RF(2:end));
zCut = find(Z<-200,1,"first");
q1(zCut:end) = 0; q2(zCut-1:end) = 0;
q1 = repmat(reshape(q1,[1 1 1 50]),[90 90 13 1]);
q2 = repmat(reshape(q2,[1 1 1 50]),[90 90 13 1]);

mskC = hFacC;
mskC(mskC > 0) = 1;
shifted_mskC = nan(size(mskC));
shifted_mskC(:,:,:,1:end-1) = mskC(:,:,:,2:end);

geoflx_file = 'F:\科研工作\阿拉伯海暖池\Data\ECCOv4.4\geoflx.nc';
geoflx = ncread(geoflx_file,'geoflx');
mskC_shifted = circshift(mskC,[0,0,0,-1]);
mskC_shifted(:,:,:,end) = 0;
mskb = mskC-mskC_shifted;
geoflx3d = repmat(geoflx,[1 1 1 50]);
geoflx3d = geoflx3d.*mskb;

hFacC = ncread(GEO_file,'hFacC');
drF = ncread(GEO_file,'drF');
drF = repmat(reshape(drF,[1,1,1,50]),[90,90,13,1]); % dim(720,360,50)

missing_date = [];
oceQsw_path = 'F:\科研工作\阿拉伯海暖池\Data\ECCOv4.4\FLUX_llc90\';
TFLUX_path = 'F:\科研工作\阿拉伯海暖池\Data\ECCOv4.4\FLUX_llc90\';
for time = datetime(1992,1,1):datetime(2017,12,31)
    % date
    yyyy = num2str(year(time)); % year
    mm = num2str(month(time),'%02d'); % month
    dd = num2str(day(time),'%02d'); % day
    if isfile([oceQsw_path,'FLUX_',yyyy,'_',mm,'_',dd,'.nc'])
        oceQsw = ncread([oceQsw_path,'FLUX_',yyyy,'_',mm,'_',dd,'.nc'],'oceQsw');
        forcH_surbsurf = (q1.*(mskC==1)-q2.*(shifted_mskC==1)).*oceQsw;
        TFLUX = ncread([TFLUX_path,'FLUX_',yyyy,'_',mm,'_',dd,'.nc'],'TFLUX');
        forcH_surf = (TFLUX-(1-(q1(:,:,:,1)-q2(:,:,:,1))).*oceQsw(:,:,:,1)).*mskC(:,:,:,1);
        forcH = cat(4,forcH_surf,forcH_surbsurf(:,:,:,2:end));
        G_forcing = ((forcH+geoflx3d)/(rhoconst*c_p))./(hFacC.*drF);
        save(['F:\科研工作\阿拉伯海暖池\Data\ECCOv4.4\forcing_\forcing_',yyyy,'_',mm,'_',dd,'.mat'],'G_forcing');
        disp([yyyy,'_',mm,'_',dd,'已计算完毕'])
    else
        missing_date = [missing_date time];
        time = time+1;
        disp([yyyy,'_',mm,'_',dd,'数据不存在'])
    end
end
save('F:\科研工作\阿拉伯海暖池\Data\ECCOv4.4\forcing_\missing_date.mat','missing_date');

%% test
load('F:\科研工作\阿拉伯海暖池\Data\ECCOv4.4\td\td_1992_01_02.mat')
load('F:\科研工作\阿拉伯海暖池\Data\ECCOv4.4\adv\adv_1992_01_02.mat')
load('F:\科研工作\阿拉伯海暖池\Data\ECCOv4.4\dif\dif_1992_01_02.mat')
load('F:\科研工作\阿拉伯海暖池\Data\ECCOv4.4\forcing\forcing_1992_01_02.mat')

G(:,:,1,1)-adv_vConvH(:,:,1,1)-adv_hConvH(:,:,1,1)-G_diffusion(:,:,1,1)-G_forcing(:,:,1,1);

load(['F:\科研工作\ColorMap_me.mat']);
subplot(2,3,1); pcolor(G(:,:,1,1)); caxis([-3e-6 3e-6]); colormap(gca,ColorMap_me); title('temperature tendency')
subplot(2,3,3); pcolor(G(:,:,1,1)-adv_vConvH(:,:,1,1)-adv_hConvH(:,:,1,1)-G_diffusion(:,:,1,1)-G_forcing(:,:,1,1)); caxis([-3e-6 3e-6]); colormap(gca,ColorMap_me);
title('res')

subplot(2,3,4); pcolor(adv_hConvH(:,:,1,1)+adv_vConvH(:,:,1,1)); caxis([-3e-6 3e-6]); colormap(gca,ColorMap_me); title('advection')
subplot(2,3,5); pcolor(G_diffusion(:,:,1,1)); caxis([-3e-6 3e-6]); colormap(gca,ColorMap_me); title('diffusion')
subplot(2,3,6); pcolor(G_forcing(:,:,1,1)); caxis([-3e-6 3e-6]); colormap(gca,ColorMap_me); title('heat flux forcing')