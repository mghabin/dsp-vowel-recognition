function Features = myMFCC( y )
    y = buffer(y,480,220); % (signal,frame size,overlap) 
    N = size(y,2);
    h = hamming(480);
    H = h*ones(1,N);
    w = y .* H ;
    f = abs(fft(w,256)).^2; % ignore complex number
    f = f(1:128,:); %take half row and all column
    %Tri = fft2melmx(Nfft, Fs, No of Triangles, width, min freq, max freq)
    Triangles = fft2melmx(128, 22050, 18, 1.0, 40, 11025);
    fmel = Triangles * f; % Mel freq. Scaling
    fmel= fmel+ mean(fmel(:)); 
    fmel = log(fmel);
    fdct = dct(fmel,14); % Ripple after 14 by training
   % Energy = sum(w.^2); 
    Features = [fdct];
    %*************** Normal Distribution ***************
    Features = bsxfun(@minus, Features, mean(Features)); 
    Features = bsxfun(@rdivide, Features, std(Features)); 
    %***************************************************
    
end

