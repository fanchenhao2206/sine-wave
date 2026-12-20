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
% This is so self-explanatory that I won't explain. Calculate the 
% new state x(n) from x(n-1) and v(n-1) where each iteration is a
% timestep of T seconds. So, it assumes that the derivative dx/dt
% remains unchanging over that timestep from state n-1 to n; roughly
% approximating the function x from state n-1 to n as a straight line
% whose gradient is v(n-1). But is that really a fair assumption? It 
% seems fair if T is very small --- like 0.00001 seconds --- but even 
% so... Spoilers, it's not a fair assumption, the method is definitively 
% unstable, the system's poles lie outside the unit circle, even for a 
% very small T. This method is also called Forward Euler, named after 
% Euler who proposed the method. Why Forward? Because 
%
% v(n) = [x(n+1)-x(n)] / T --- (1)
%
% So, during state n, presume that x(n) and v(n) will be calculated. Now,
% during new state n+1, we use v(n) to calculate the new state x(n+1).
% So, that expression (1), is saying that v(n), despite being calculated
% in the current iteration --- using v(n-1) and x(n-1) --- it represents
% actually the gradient of the line between x(n) and the future x(n+1);
% exactly what we were saying!
%
% In a sentence, the v(n) that we calculate in the current state, actually
% represents the gradient of the line from the current state to the future
% state. It's calculated in the present, but it represents something to 
% happen in the future. But of course, there is no way to predict the future;
% that is why it is only an approximation, and it turns out if left to run
% its course, the accumulated erorr necessarily will explode to infinity... 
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

% Clearly, this only works well for very small timesteps; but even then
% it could be prone to explosion! But how to reduce, make stable?
%
% One idea, is to not assume that the derivative will not change over
% the duration of a timestep; that is the key assumption that drives 
% the previous method, referred to as Forward Euler. Specifically, it 
% relies on the idea that over a small enough timestep, the derivative 
% changes very little, so the estimated state from Forward Euler and the 
% actual state from solving the differential equation, should produce a
% small enough error, to be useful enough in a discretised simulation...

%% Backward Euler
% So, we don't assume the derivative will not change over a timestep. 
% Now what? Well, the idea is to refuse to take that derivative value as
% is, using it to get the next iteration of state...
