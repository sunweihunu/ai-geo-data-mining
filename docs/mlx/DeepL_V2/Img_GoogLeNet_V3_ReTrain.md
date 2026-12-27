# Img_GoogLeNet_V3_ReTrain.mlx

「深度学习（DeepL）」目录 · 对应书稿 **第11章 深度学习** · 6.6 KB · 代码 136 行

<p class="refcode-actions"><a class="md-button" href="https://matlab.mathworks.com/open/github/v1?repo=sunweihunu/ai-geo-data-mining&file=docs/mlx/src/DeepL_V2/Img_GoogLeNet_V3_ReTrain.mlx" target="_blank" rel="noopener">在 MATLAB Online 中打开 ↗</a> <button class="md-button mlxcopy" type="button">复制代码</button> <a class="md-button" href="../../src/DeepL_V2/Img_GoogLeNet_V3_ReTrain.mlx" download>下载 Img_GoogLeNet_V3_ReTrain.mlx</a></p>

!!! tip "MATLAB 实时脚本（.mlx）"

    本页是该实时脚本内代码与文字的网页摘录（脚本保存时未存运行输出，故无结果展示；在 MATLAB 中运行即可查看）。「复制代码」复制脚本全部代码，「下载」保存原始 .mlx 文件，「在 MATLAB Online 中打开」在本站仓库推送到 GitHub 后生效。

!!! note "运行前准备"

    请安装 Deep Learning Toolbox Model for GoogLeNet Network 支持包。用 MATLAB 打开 [MathWorks 迁移学习示例](https://www.mathworks.com/help/deeplearning/gs/get-started-with-transfer-learning.html)，将示例中的 `MerchData.zip` 复制到本脚本所在目录。

**训练深度学习网络以对新图像进行分类**

此示例使用： Deep Learning Toolbox Model for GoogLeNet Network

## 脚本内容

```matlab
% 训练深度学习网络以对新图像进行分类
% 此示例使用：
% Deep Learning Toolbox Model for GoogLeNet Network
% Deep Learning Toolbox

% 此示例说明如何使用迁移学习来重新训练卷积神经网络以对新图像集进行分类。
% 预训练的图像分类网络已经对超过一百万个图像进行了训练，可以将图像分为 1000 个对象类别，例如键盘、咖啡杯、铅笔和多种动物。这些网络已基于大量图像学习了丰富的特征表示。网络以图像作为输入，然后输出图像中对象的标签以及每个对象类别的概率。
% 深度学习应用中常常用到迁移学习。您可以采用预训练的网络，基于它学习新任务。与使用随机初始化的权重从头训练网络相比，通过迁移学习来微调网络要更快更简单。您可以使用较少数量的训练图像快速地将已学习的特征迁移到新任务。
```

## 加载数据

解压缩新图像并加载这些图像作为图像数据存储。这个非常小的数据集只包含 75 个图像。将数据划分为训练数据集和验证数据集。将 70% 的图像用于训练，30% 的图像用于验证。

```matlab
% 数据来自 MathWorks 的迁移学习示例。若缺少压缩包，运行
% openExample('nnet/GetStartedWithTransferLearningExample')
% 将示例文件夹中的 MerchData.zip 复制到本脚本所在目录。
archive = fullfile(fileparts(mfilename('fullpath')),'MerchData.zip');
if ~isfile(archive)
    archive = 'MerchData.zip';
end
if ~isfile(archive)
    error('请从 MathWorks 迁移学习示例获取 MerchData.zip，放在脚本目录或当前文件夹中。');
end
imageFolder = fullfile(tempdir,'MerchData');
unzip(archive,imageFolder);
imds = imageDatastore(imageFolder, ...
    'IncludeSubfolders',true, ...
    'LabelSource','foldernames');
[imdsTrain,imdsValidation] = splitEachLabel(imds,0.7);
% 加载预训练网络
% 加载预训练的 GoogLeNet 网络。如果未安装 Deep Learning Toolbox™ Model for GoogLeNet Network 支持包，则软件会提供下载链接。

% 以下层名和冻结范围针对 GoogLeNet。更换网络时，请先检查网络结构。

net = googlenet;
% 使用 analyzeNetwork 可以交互可视方式呈现网络架构以及有关网络层的详细信息。

analyzeNetwork(net)


% 网络的 Layers 属性的第一个元素是图像输入层。对于 GoogLeNet 网络，该层需要大小为 224×224×3 的输入图像，其中 3 是颜色通道数。其他网络可能需要不同大小的输入图像。例如，Xception 网络需要大小为 299×299×3 的图像。

net.Layers(1)
% ans =
%   ImageInputLayer with properties:
%
%                       Name: 'data'
%                  InputSize: [224 224 3]
%
%    Hyperparameters
%           DataAugmentation: 'none'
%              Normalization: 'zerocenter'
%     NormalizationDimension: 'auto'
%                       Mean: [224×224×3 single]

inputSize = net.Layers(1).InputSize;
```

## 替换最终层

网络的卷积层会提取最后一个可学习层和最终分类层用来对输入图像进行分类的图像特征。GoogLeNet 中的 'loss3-classifier' 和 'output' 这两个层包含有关如何将网络提取的特征合并为类概率、损失值和预测标签的信息。要对预训练网络进行重新训练以对新图像进行分类，请将这两个层替换为适合新数据集的新层。

从预训练的 GoogLeNet 中提取层图，按名称替换最后的全连接层和分类输出层。

```matlab
lgraph = layerGraph(net);
numClasses = numel(categories(imdsTrain.Labels));

% 将全连接层的输出数改为新数据集的类别数，提高新层的学习率。
newLearnableLayer = fullyConnectedLayer(numClasses, ...
    'Name','new_fc', ...
    'WeightLearnRateFactor',10, ...
    'BiasLearnRateFactor',10);
lgraph = replaceLayer(lgraph,'loss3-classifier',newLearnableLayer);

% trainNetwork 将根据训练数据设置新分类层的类别标签。
newClassLayer = classificationLayer('Name','new_classoutput');
lgraph = replaceLayer(lgraph,'output',newClassLayer);
% 要检查新层是否正确连接，请绘制新的层次图并放大网络的最后几层。

figure('Units','normalized','Position',[0.3 0.3 0.4 0.4]);
plot(lgraph)
ylim([0,10])


% 冻结初始层
% 现在，网络已准备好针对新的图像集进行重新训练。您也可以选择将较浅网络层的学习率设置为零，来“冻结”这些层的权重。在训练过程中，trainNetwork 不会更新已冻结层的参数。由于不需要计算已冻结层的梯度，因此冻结多个初始层的权重可以显著加快网络训练速度。如果新数据集很小，冻结较浅的网络层还可以防止这些层过拟合新数据集。
%
% GoogLeNet 前 10 层中，只有卷积层有可学习的权重和偏置。
% 用同名层原位替换，保持分支和连接关系不变。
layers = lgraph.Layers;
for i = 1:10
    layer = layers(i);
    if isa(layer,'nnet.cnn.layer.Convolution2DLayer')
        layer.WeightLearnRateFactor = 0;
        layer.BiasLearnRateFactor = 0;
        lgraph = replaceLayer(lgraph,layer.Name,layer);
    end
end

% 训练网络
% 网络要求输入图像的大小为 224×224×3，但图像数据存储中的图像具有不同大小。使用增强的图像数据存储可自动调整训练图像的大小。指定要对训练图像执行的附加增强操作：沿垂直轴随机翻转训练图像，以及在水平和垂直方向上随机平移训练图像最多 30 个像素并将训练图像缩放最多 10%。数据增强有助于防止网络过拟合和记忆训练图像的具体细节。

pixelRange = [-30 30];
scaleRange = [0.9 1.1];
imageAugmenter = imageDataAugmenter( ...
    'RandXReflection',true, ...
    'RandXTranslation',pixelRange, ...
    'RandYTranslation',pixelRange, ...
    'RandXScale',scaleRange, ...
    'RandYScale',scaleRange);
augimdsTrain = augmentedImageDatastore(inputSize(1:2),imdsTrain, ...
    'DataAugmentation',imageAugmenter);
% 要在不执行进一步数据增强的情况下自动调整验证图像的大小，请使用增强的图像数据存储，而不指定任何其他预处理操作。

augimdsValidation = augmentedImageDatastore(inputSize(1:2),imdsValidation);
% 指定训练选项。将 InitialLearnRate 设置为较小的值以减慢尚未冻结的迁移层中的学习速度。在上一步中，您增大了最后一个可学习层的学习率因子，以加快新的最终层中的学习速度。这种学习率设置组合会加快新层中的学习速度，减慢中间层中的学习速度，停止较浅的冻结层中的学习。

% 指定要训练的轮数。执行迁移学习时，所需的训练轮数相对较少。一轮训练是对整个训练数据集的一个完整训练周期。指定小批量大小和验证数据。每轮计算一次验证准确度。

miniBatchSize = 10;
valFrequency = floor(numel(augimdsTrain.Files)/miniBatchSize);
options = trainingOptions('sgdm', ...
    'MiniBatchSize',miniBatchSize, ...
    'MaxEpochs',6, ...
    'InitialLearnRate',3e-4, ...
    'Shuffle','every-epoch', ...
    'ValidationData',augimdsValidation, ...
    'ValidationFrequency',valFrequency, ...
    'Verbose',false, ...
    'Plots','training-progress');
% 使用训练数据训练网络。默认情况下，trainNetwork 使用 GPU（如果有）。这需要 Parallel Computing Toolbox™ 和支持的 GPU 设备。有关受支持设备的信息，请参阅GPU Support by Release (Parallel Computing Toolbox)。否则，trainNetwork 将使用 CPU。您还可以使用 trainingOptions 的 'ExecutionEnvironment' 名称-值对组参数指定执行环境。由于数据集很小，因此训练很快。

net = trainNetwork(augimdsTrain,lgraph,options);
% 对验证图像进行分类
% 使用经过微调的网络对验证图像进行分类，并计算分类准确度。

[YPred,probs] = classify(net,augimdsValidation);
accuracy = mean(YPred == imdsValidation.Labels)
% 显示四个示例验证图像及预测的标签，以及具有这些标签的图像的预测概率。

idx = randperm(numel(imdsValidation.Files),4);
figure
for i = 1:4
    subplot(2,2,i)
    I = readimage(imdsValidation,idx(i));
    imshow(I)
    label = YPred(idx(i));
    title(string(label) + ", " + num2str(100*max(probs(idx(i),:)),3) + "%");
end
```
