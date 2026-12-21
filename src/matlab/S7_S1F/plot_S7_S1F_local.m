base=fileparts(mfilename('fullpath'));
% Rows are bouts, columns are flies. By default use all Excel values unchanged.
% Set useArchivedDots=true to reproduce the two differing saved scatter points.
useArchivedDots=false;
series=[787 782 781 775 769;786 783 780 776 770;785 784 779 777 768];
suffix={'PREONLY','cells'}; sheets={'cells_pre','cells_smooth'};
metrics={'meanDffPre','meanDffPost'};
mergedWorkbook=fullfile(base,'Excel','merged_S7_S1F_metrics_cells.xlsx');
assert(exist(mergedWorkbook,'file')==2,'Missing merged workbook:\n%s',mergedWorkbook);
tag='Excel';
if useArchivedDots, tag='ArchivedDots'; end
out=fullfile(base,'Plots'); if ~isfolder(out), mkdir(out); end
figure('Color','w','Position',[50 50 820 510]);hold on
conditions=["Baseline","Song"]; state=rng;rng(1);
for b=1:3
 for c=1:2
  y=[]; ids=[]; x=b+(2*c-3)*.18;
  for f=1:5
    id=series(b,f);
    sourceFile=sprintf('TSeries-05082024-1742-%d_metrics_%s.xlsx',id,suffix{c});
    Tall=readtable(mergedWorkbook,'Sheet',sheets{c},'VariableNamingRule','preserve');
    keep=strcmp(string(Tall.SourceFile),sourceFile);
    T=Tall(keep,:);
    assert(~isempty(T),'No rows found for %s in sheet %s',sourceFile,sheets{c});
    values=T.(metrics{c}); values=values(:); assert(all(isfinite(values)));
    if id==768 && c==1
      fprintf('Recording 768 baseline differs from the archived graph in rows 1 and 2. Mode = %s\n',tag);
      if useArchivedDots
        assert(all(abs(values(1:2)-[0.268274400020292;0.3103341330680555])<1e-12));
        values(1:2)=[0.308164758153603;0.254123044826254];
      end
    end
    y=[y;values]; ids=[ids;repmat(f,numel(values),1)];
  end
  assert(numel(y)==20 && numel(unique(ids))==5);
  [density,yy]=ksdensity(y);width=.18*density/max(density);
  patch([x-width fliplr(x+width)],[yy fliplr(yy)],[.95 .95 .95],'EdgeColor',[.7 .7 .7]);
  scatter(x+.27*(rand(size(y))-.5),y,12,repmat(.8-.15*(c-1),1,3),'filled');
  v=accumarray(ids,y,[],@mean);face=[1 1 1]*(2-c);
  scatter(x+.10*(rand(size(v))-.5),v,40,'MarkerEdgeColor','k','MarkerFaceColor',face);
  errorbar(x,mean(v),std(v)/sqrt(5),'k','LineWidth',2,'CapSize',10);
  fprintf('Bout %d %s mean %.8f\n',b,conditions(c),mean(v));
 end
end
rng(state);xticks(1:3);xticklabels({'Song bout 1','Song bout 2','Song bout 3'});
ylabel('\DeltaF/F');title('Open circles = baseline     Filled circles = song');set(gca,'Color','w','XColor','k','YColor','k');
ax=gca;ax.Title.Color='k';

set(gcf,'Name',tag);
savefig(gcf,fullfile(out,['Panel_F_' tag '.fig']));
exportgraphics(gcf,fullfile(out,['Panel_F_' tag '.png']),'Resolution',180);
