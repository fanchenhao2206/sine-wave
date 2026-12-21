%% Notes on "The perfect (sine) wave", ch6 of mit 6.003.f.11 readings
close all;
T = 0.01; % timestep in seconds
N = 10000 * 10; % simulation duration in samples

%% Forward Euler: Modelling the differential equation a = -x
% Which turns out to have the general solution
%     x = A.sin(t + phi), 
% so, ideally expect a perfect sine wave :)

x = zeros(N,1); % position
v = zeros(N,1); % change in position
a = zeros(N,1); % change in velocity

% Initial conditions
x(1) = 0;
v(1) = 5;
a(1) = -x(1);

% Simulate
%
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
% its course, the accumulated error necessarily will explode to infinity... 
for n = 2:N
	x(n) = x(n-1) + (v(n-1) * T);
	v(n) = v(n-1) + (a(n-1) * T);
	a(n) = -x(n);
end

% Plot
fig = figure;
t = tiledlayout(2,1,"TileSpacing","compact","Padding","compact");
title(t, "Forward Euler: simulating the differential equation a = -x");

nexttile;
plot((1:10000) * T, x(1:10000));
xlabel("time (s)");
ylabel("amplitude");
title("small timescale");

nexttile;
plot((1:N) * T, x);
xlabel("time (s)");
ylabel("amplitude");
title("larger timescale");
exportgraphics(fig, "forward-euler-1.png");

%% Forward Euler: Alternatively...
% a(n) = -x(n) means a(n-1) = -x(n-1), so that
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
title(t, "Forward Euler: simulating the differential equation a = -x");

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

exportgraphics(fig, "forward-euler-2.png");

%% Backward Euler
% With Forward Euler, we calculate each state x(n), v(n), treating
% v(n) as the gradient of a line from x(n) to next state x(n+1). With 
% Backward Euler, we calculate each state x(n), v(n), and instead 
% treat v(n) as the gradient of a line from the previous state x(n-1)
% to current state x(n). In other words, x(n) and v(n) are heavily 
% intertwined; v(n) needs to be so, so that x(n-1) + T * v(n) == x(n)
% So, even though we have x(n-1) and v(n-1) already, we can't obtain 
% an explicit formulation for x(n), like we could for Forward Euler.
% Instead, we have an implicit equation here, that we solve with another
% implicit equation(s) to obtain closed forms for x(n) and v(n). This is
% simple Gaussian elimination, pre-computed wrt the system's parameters 
% itself (so, O(1) wrt simulation time), before simulation of N steps, 
% so this is not any slower than the Forward Euler method, wrt Big-O. 
%
% So, we have x(n-1) + T * v(n) == x(n) and 
%             v(n-1) + T * a(n) == v(n), but of course a(n) = -x(n)
% So, we have v(n-1) - T * x(n) == v(n).
%
% Solving these two equations, implicit in the sense that neither 
% provide an explicit formulation for x(n) or v(n), by themselves:
%
%             x(n) == x(n-1) + T * [v(n-1) - T * x(n)]
% (1 + T^2) * x(n) := x(n-1) + T * v(n-1)
%             v(n) == v(n-1) - T * [x(n-1) + T * v(n)]
% (1 + T^2) * v(n) := v(n-1) - T * x(n-1)
%
% Which is interesting right, because these are not that different
% from the Forward Euler formulations; take x(n-1) and increment it
% by v(n-1) applied to a timestep of T. The modification, is that the
% resultant prediction, is scaled down by a factor of (1 + T^2), the
% smaller the timestep, the smaller the scaling down; fair enough!
% And... That's what makes this system, on the other hand, always 
% stable! It's poles are inside the unit circle. Of course, it also 
% means that the sinusoid generated is a decaying one; it will reach
% and spiral down to zero inevitably.

x = zeros(N,1); % position
v = zeros(N,1); % change in position

% Initial conditions
x(1) = 0;
v(1) = 5;

% Simulate
for n = 2:N
	x(n) = (x(n-1) + (v(n-1) * T)) / (1 + T^2);
	v(n) = (v(n-1) - (x(n-1) * T)) / (1 + T^2);
end

% Plot
fig = figure;
t = tiledlayout(2,1,"TileSpacing","compact","Padding","compact");
title(t, "Backward Euler: simulating the differential equation a = -x");

nexttile;
plot((1:10000) * T, x(1:10000));
xlabel("time (s)");
ylabel("amplitude");
title("small timescale");

nexttile;
plot((1:N) * T, x);
xlabel("time (s)");
ylabel("amplitude");
title("larger timescale");
exportgraphics(fig, "backward-euler-1.png");

% Plot
fig = figure;

t = tiledlayout(fig, 1, 2, "TileSpacing", "compact", "Padding", "compact");
title(t, "Backward Euler: simulating the differential equation a = -x");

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

exportgraphics(fig, "backward-euler-2.png");

%% Trapezoidal Rule
% The Trapezoidal Rule, is an effective way of approximating 
% definite integrals. Somehow it can also be used to approximate
% the next states of differential equation systems? Well... it's 
% the idea that is useful. Specifically, the sense that if the
% upper rectangle f(b) * dt is too big of an estimate, and the 
% lower rectangle f(a) * dt is too small of an estimate, then 
% just take the average of the two: 1/2 * |(f(b)-f(a)| * dt gives
% the upper triangle of the trapezoid, and min(f(a),f(b)) * dt 
% gives the lower rectangle of the trapezoid. The sum is:
%
%   1/2 * |(f(b)-f(a)| * dt + min(f(a),f(b)) * dt
% = 1/2 * (f(b)-f(a)) * dt + f(a) * dt, if f(a) <= f(b),
% = 1/2 * (f(b)+f(a)) * dt, or
% = 1/2 * (f(a)-f(b)) * dt + f(b) * dt, if f(a) > f(b),
% = 1/2 * (f(a)+f(b)) * dt === 1/2 * (f(b)+f(a)) * dt, so
%
% => 1/2 * (f(a)+f(b)) * dt
%
% For approximating the next step of the differential equation, 
% it's the same idea; Forward Euler is too big of an estimate, 
% Backward Euler is too small of an estimate, so we take the 
% average of the two. Specifically, from Forward Euler we have
%
% x(n) = x(n-1) + T * v(n-1)
% 
% obtaining an explicit formula for x(n) in terms of previous 
% states x(n-1) and v(n-1). And from Backward Euler we have
%
% x(n) = x(n-1) + T * v(n)
%
% obtaining an implicit formula for x(n), where v(n) depends 
% on x(n), so this must be solved --- with other implicit formula
% that define the system --- to obtain a closed form for x(n).
% Forward Euler is too aggressive, Backward Euler is too stable;
% Why not take the average? An idea, from the Trapezoidal rule.
%
% x(n) = x(n-1) + (T/2) * (v(n) + v(n-1))
% v(n) = v(n-1) - (T/2) * (x(n) + x(n-1))
%
% which of course, is still an implicit formula for x(n) and v(n),
% but solving it is just another Gaussian elimination; not scary,
% and once have obtained the closed forms, see that it simulates
% the differential equations most accurately!!

x = zeros(N,1); % position
v = zeros(N,1); % change in position

% Initial conditions
x(1) = 0;
v(1) = 5;

% Simulate
for n = 2:N
	x(n) = ((1-(T^2/4))*x(n-1) + T*v(n-1)) / (1+(T^2/4));
	v(n) = ((1-(T^2/4))*v(n-1) - T*x(n-1)) / (1+(T^2/4));
end

% Plot
fig = figure;
t = tiledlayout(2,1,"TileSpacing","compact","Padding","compact");
title(t, "Trapezoidal Rule: simulating the differential equation a = -x");

nexttile;
plot((1:10000) * T, x(1:10000));
xlabel("time (s)");
ylabel("amplitude");
title("small timescale");

nexttile;
plot((1:N) * T, x);
xlabel("time (s)");
ylabel("amplitude");
title("larger timescale");
exportgraphics(fig, "trapezoidal-1.png");

% Plot
fig = figure;

t = tiledlayout(fig, 1, 2, "TileSpacing", "compact", "Padding", "compact");
title(t, "Trapezoidal Rule: simulating the differential equation a = -x");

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

exportgraphics(fig, "trapezoidal-2.png");
