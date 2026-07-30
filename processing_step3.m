

function [newBinaryImage] = processing_step3(img,threshold)
img = bwareaopen(img,threshold);

se = strel('disk',3);
img = imclose(img,se); 

BlurImg = imgaussfilt(double(img), 1.5);
newBinaryImage = BlurImg > 0.2;



end