
%主成分分析（第三套方法）
clear                                       %清理内存        
% load C:\MATLAB7\work\cities2003           
cities2003   %调出保存的数据
X=zscore(data);                            %原始数据集合集体标准化
[n,m]=size(data);                          %计算矩阵的行数和列数

% [E,score,eigv,T]=princomp(X);              %调用主成分分析程序 princomp
[E,score,eigv,T]=pca(X);              %调用主成分分析程序
per=100*eigv/sum(eigv);                    %计算方差贡献百分比
Cum=cumsum(per);                           %计算方差贡献累计百分比
figure(1);                                 %创建第一个图形窗口
pareto(per);                               %将贡献率绘制成直方图
xlabel('Component number');                %横轴标签(成分数)
ylabel('Eigenvalue');                      %纵轴标签(特征值)
lambda=diag(eigv);                         %用特征值构成对角阵
C=sqrtm(lambda);                           %将对角矩阵对角线元素化为平方根
A=-E*C;                                    %计算载荷矩阵(转换为负值)
Co1=A(:,1).^2;                             %提取1个主成分的公因子方差
Co2=Co1+A(:,2).^2;                         %提取2个主成分的公因子方差
Co3=Co2+A(:,3).^2;                         %提取3个主成分的公因子方差
Co4=Co3+A(:,4).^2;                         %提取4个主成分的公因子方差
Comm=[Co1,Co2,Co3,Co4];                    %将4个公因子方差向量合并为一个矩阵
H=A(:,1:2);                                %提取第一、第二主成分的载荷
stdr=std(score);                           %计算主成分得分的标准差
F=-score./stdr(ones(n,1),:);               %主成分得分集体标准化(转换为负值)
Fe=F(:,1:2);                               %提取第一、第二主成分的得分
figure(2);                                 %创建第二个图形窗口
plot(H(:,1),H(:,2),'rO');                  %打印二维载荷散点图
xlabel('PC axis1')                         %横轴标签(主轴1)
ylabel('PC axis2')                         %纵轴标签(主轴2)
text(H(:,1),H(:,2),varname,'FontSize',9,'Color','r');  %静态标注变量（原为交互式gname）
figure(3);                                 %创建第三个图形窗口
plot(Fe(:,1),Fe(:,2),'b+');                %打印二维主成分散点图
xlabel('PC1 score')                        %横轴标签(第一主成分得分)
ylabel('PC2 score')                        %纵轴标签(第二主成分得分)
text(Fe(:,1),Fe(:,2),casename,'FontSize',9);  %静态标注城市（原为交互式gname）
R=cov(X);                                  %计算并输出协方差矩阵
Rp=H*H';                                   %计算再生相关矩阵
Re=R-Rp;                                   %计算相关矩阵的残差矩阵
%残差分析
[Resi,Reco]=pcares(data,4);                %计算残差矩阵和重构矩阵
Sumsq=sum(Resi(:).^2);                     %计算残差平方和

%从协方差矩阵出发
% load C:\MATLAB7\work\cities2003              %调出保存的数据
mv=mean(data);                               %计算各变量的均值
st=std(data);                                %计算各变量的标准差
[n,m]=size(data);                            %计算矩阵的函数和列数
X=(data-mv(ones(n,1),:))./st(ones(n,1),:);   %原始数据集体标准化
% V=data-mv(ones(n,1),:);                      %原始数据中心化
Y=data-mv(ones(n,1),:);                      %原始数据中心化
R=Y'*Y/(n-1);                                %计算原始数据的协方差
R=cov(X);                                    %计算相关系数矩阵
[E, eigv, expl]=pcacov(R);                   %从协方差矩阵出发

% 绘制各城市综合得分与 Hotelling T² 统计量的关系图
% 按 PCA_M01 的方法，将取反后的各主成分得分相加，每行对应一个城市。
TScore = sum(-score,2);
figure;
plot(TScore,T,'ro');
xlabel('TScore');
ylabel('Hotelling T^2');
hold on
% 保留城市原顺序，仅对拟合曲线的横坐标排序，避免折返。
b = polyfit(TScore,T,2);
xFit = sort(TScore);
plot(xFit,polyval(b,xFit),'b-');
hold off
