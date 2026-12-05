close all;
T = 0.01; % timestep in seconds
N = 10000 * 10; % simulation duration in samples

%% Modelling the differential equation a = -x
% Which turns out to have the general solution, 
% x = A.sin(t + phi)

x = zeros(N,1); % position
v = zeros(N,1); % change in position
a = zeros(N,1); % change in velocity

% Initial conditions
x(1) = 0;
v(1) = 5;
a(1) = -x(1);

% Simulate
for n = 2:N
	x(n) = x(n-1) + (v(n-1) * T);
	v(n) = v(n-1) + (a(n-1) * T);
	a(n) = -x(n);
end

% Plot
fig = figure;
t = tiledlayout(2,1,"TileSpacing","compact","Padding","compact");
title(t, "simulating the differential equation a = -x");

nexttile;
plot((1:10000) * T, x(1:10000));
xlabel("time (s)");
ylabel("amplitude");
title("appears to work fine over a small timescale");

nexttile;
plot((1:N) * T, x);
xlabel("time (s)");
ylabel("amplitude");
title("but numerical instability rears its head over a larger timescale");
exportgraphics(fig, "euler-1.png");

%% Alternatively...
% Because, a(n) = -x(n) means a(n-1) = -x(n-1), so that
% v(n) = v(n-1) + (a(n-1) * T) = v(n-1) - (x(n-1) * T)
%
% This actually gives more intuition: x follows v blindly,
% but v itself is dependent on x; the larger x is, the more
% v wants to reduce, slowing x down, all the way until it 
% goes negative, so that x starts heading backward, and the 
% cycle continues in the other direction now; a sine wave!!

x = zeros(N,1); % position
v = zeros(N,1); % change in position

% Initial conditions
x(1) = 0;
v(1) = 5;

% Simulate
for n = 2:N
	x(n) = x(n-1) + (v(n-1) * T);
	v(n) = v(n-1) - (x(n-1) * T);
end

% A cool plot to make, is to realise that even for the general 
% solution x = A.sin(t + phi), that v = A.cos(t + phi); x and v
% for arbitrary phi, are in lockstep of 90 degrees phase difference

% Plot
fig = figure;

t = tiledlayout(fig, 1, 2, "TileSpacing", "compact", "Padding", "compact");
title(t, "simulating the differential equation a = -x");

step = 5;

nexttile;
scatter(x(1:step:1000), v(1:step:1000), 8, 1:step:1000, ".");
colormap cool;
cb = colorbar;
cb.Label.String = 'Sample';
box on;
axis equal;
grid on;
xlim([-10, 10]);
ylim([-10, 10]);
xlabel("position");
ylabel("velocity");
title("small timescale");

nexttile;
scatter(x(1:step:10000), v(1:step:10000), 8, 1:step:10000, ".");
colormap cool;
cb = colorbar;
cb.Label.String = 'Sample';
box on;
axis equal;
grid on;
xlim([-10, 10]);
ylim([-10, 10]);
xlabel("position");
ylabel("velocity");
title("larger timescale");

exportgraphics(fig, "euler-2.png");

%% Backward Euler
