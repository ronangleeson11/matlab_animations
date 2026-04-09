read = false;
before_image = "hk.jpg";
after_image = "hkjump.png";

if read
    before = imread(before_image); 
    beforeOut = Jpeg2pointsConverter(before, 220);
    save("before","beforeOut");
    after = imread(after_image);
    afterOut = Jpeg2pointsConverter(after, 220);
    save("after","afterOut");
else
    load("before.mat")
    load("after.mat")
end

figure
axis([-2000 3000 -2000 2000]);
hold on

HK = beforeOut;
plot(HK(1, :), HK(2, :), 'k.');
drawnow
HK = rotate(HK, 360, 120);
HK = shift(HK, 270, 1500, 15);
HK = partD(HK, 360);

%{
HK = beforeOut;
HK = morph(HK, afterOut, 100);
pause(1)
HK = shift(HK, 0, 1000, 25);
pause(1)
HK = rotate(HK, 360, 120);
pause(1)
HK = shear(HK, 2, 0);
pause(1)
HK = morph(HK, beforeOut, 60);
pause(5)
HK = shift(HK, 270, 1500, 15);
pause(5)
HK = shift(HK, 180, 3000, 30);
%}

% fill(HK(1,:), HK(2,:), 'r')
% plot(HK(1, :), HK(2, :), 'r.');
% drawnow

function out = rotate(A, deg, steps)
    rad = pi*deg/180;
    R = [cos(rad/steps) -sin(rad/steps); sin(rad/steps),  cos(rad/steps)];
    Arot = A;
    for i = 1:steps
        cla
        Arot = R * Arot;
        plot(Arot(1, :), Arot(2, :), 'k.');
        drawnow
    end
    out = Arot;
end

function out = rotateAnywhere(A, deg, steps)
    rad = pi*deg/180;
    R = [cos(rad/steps) -sin(rad/steps); sin(rad/steps), cos(rad/steps)];
    center = mean(A, 2);
    Acenter = A - center;
    Arot = Acenter;
    for i = 1:steps
        cla
        Arot = R * Arot;
        Aplot = Arot + center;
        plot(Aplot(1, :), Aplot(2, :), 'k.');
        drawnow
    end
    out = Aplot;
end

function out = partD(A, steps)
    center = mean(A,2);
    Acenter = A - center;
    h = 2;
    for k = 1:steps
        cla
        angle = (k/steps) * 2*pi;
        R = [cos(angle) -sin(angle); sin(angle)  cos(angle)];
        if k <= steps/2
            shearAmount  = (k/(steps/2));
        else
            shearAmount  = (steps - k)/(steps/2);
        end
        S = [1 shearAmount *h; 0 1];
        Aplot = S * R * Acenter + center;
        plot(Aplot(1,:), Aplot(2,:), 'k.')
        drawnow
    end
    out = A;
end

function out = shift(A, deg, len, steps)
    rad = pi * deg/180;
    up = len * sin(rad);
    right = len * cos(rad);
    [m,n]=size(A);
    vv = [right; up] / steps;
    Shift = vv * ones(1, n);
    Ashift = A;
    for i = 1:steps
        cla
        Ashift = Ashift + Shift;
        plot(Ashift(1, :), Ashift(2, :), 'k.');
        drawnow
    end
    out = Ashift;
end

function out = shear(A, h, v)
    S = [1 h; v 1];
    Ashear = S * A;
    cla
    plot(Ashear(1, :), Ashear(2, :), 'k.');
    drawnow
    out = Ashear;
end

function out = morph(A, B, steps)
    n1 = size(A, 2);
    n2 = size(B, 2);
    if n1 > n2
        diff = n1 - n2;
        idx = round(n2/2);
        vv = B(:, idx);
        ExtraPts = vv * ones(1, diff);
        B = [B(:, 1:idx), ExtraPts, B(:, idx + 1:end)];
    elseif n2 > n1
        diff = n2 - n1;
        idx = round(n1/2);
        vv = A(:, idx);
        ExtraPts = vv * ones(1, diff);
        A = [A(:, 1:idx), ExtraPts, A(:, idx + 1:end)];
    end
    steps = linspace(0, 1, steps);
    for i = steps
        cla
        Amorph = (1 - i)*A + i*B;
        plot(Amorph(1, :), Amorph(2, :), 'k.')
        drawnow
    end
    out = Amorph;
end
