a = .3048; %meter/feet
g = 9.81; %m/s^2 
Cd_brakes=1.3;

%Initial Conditions ( m;m/s)
zBurn = [3236.9;803]*a;
zMaxQ = [3640.5;811]*a;
zCoast = [5990;731]*a;
zFail = [6560.2;694]*a;

z0 = zCoast;

% Define the time span for the simulation
tspan = [0 120];

function dz = freeFall_eom(t,z,g,Cd_brakes,A_brakes,delta_T)
    D = .5*.3048; %diameter of rocket half a foot (m)"
    m = 50.12; % mass of rocket (kg)
    A = pi*(D/2)^2; % cross sectional area of rocket (m^2)
    Cd = .52; % drag coeff of rocket
    t;
    x = z(1); %extract values from dynamic state
    dx = z(2);
    rho = alt_2_rho(x,g,delta_T);

    % Calculate  acceleration due to drag force
    Fd = (.5*rho/m)*(dx^2)*((Cd*A)+(A_brakes*Cd_brakes));

    % Change in dynamic state
    dz = [dx; -Fd-g];
end


function rho = alt_2_rho(x,g,delta_T) % pressure at a given altitude above sea-level (estimate) Temperature shift (integrator version)
    P0 = 101325; %Pa
    L = .0065; %K/m
    T0 = 288.15; % K
    M = .02896; % kg/mol
    R = 8.31446; % J/(mol*K)
    g = 9.81;
    P = P0.*((1+(L.*x./(T0+delta_T))).^(-1*g.*M./(R.*L)));
    T = (T0+delta_T) - L*x;
    rho = P/((R/M)*T);
end

function rho = alt_2_rho2(x,g) % alt_2_rho as an array function where time stamps are explicit
    P0 = 101325; %Pa
    L = .0065; %K/m
    T0 = 288.15; % K
    M = .02896; % kg/mol
    R = 8.31446; % J/(mol*K)
    g = 9.81;
    P = P0.*((1+(L.*x./T0)).^(-1*g.*M./(R.*L)));
    T = (T0) - L*x;
    rho = P/((R/M)*T);
end

maxHeight = odeset('Events', @myEvent);
function [value, isterminal, direction] = myEvent(t, z)
    value = z(2);     % velocity
    isterminal = 1;   % stop integration
    direction  = -1;  % only trigger when going + → -
end

function [h_end,t_end] = get_height(Cd_brakes,A_brakes_f2,delta_T,a,g,tspan,z0,event)
    A_brakes = A_brakes_f2*a*a;
    [t,z] = ode45(@(t,z)freeFall_eom(t,z,g,Cd_brakes,A_brakes,delta_T),tspan,z0,event);
    h_end = z(end,1)/a;
    t_end = t(end);
end


%{
subplot(1,1,1)
A = linspace(0,1,100);
H = arrayfun(@(x) get_height(Cd_brakes,x,0,a,g,tspan,z0,maxHeight)/1000, A);
plot(A,H)
title('Cross Sectional Area vs Apogee Cd=1.17, T0 = 15°C');
xlabel('Cross Sectional Area ft^2');
ylabel('Height ASL 1000 ft');
get_height(Cd_brakes,.202,0,a,g,tspan,z0,maxHeight)/1000
%}

%{
%--------------------------------------------------------------------------
subplot(1,1,1)
A_brakes_10k = .222;
A = linspace(-10,10,100);
H = arrayfun(@(x) get_height(Cd_brakes,A_brakes_10k,x,a,g,tspan,z0,maxHeight)/1000, A);
plot(A,H)
title('Temperature Variation vs Apogee Cd=1.3, T0 = 288.08 K, A_brakes = .20202 ft');
xlabel('Temperature Variation K');
ylabel('Height ASL 1000 ft');
%--------------------------------------------------------------------------

%}


A_brakes_10k = 0.236*a*a;
[t,z] = ode45(@(t,z)freeFall_eom(t,z,g,Cd_brakes,A_brakes_10k,0),tspan,z0,maxHeight);

subplot(2,2,1)
plot(t,z(:,1)./a,'r') %convert back into feet
h_max = z(end,1)/a;
title('Altitude vs Time');
xlabel('Time t');
ylabel('Height ft');

subplot(2,2,2)
rho = arrayfun(@alt_2_rho2,z(:,1));
plot(t,rho,'m') %kg/m^3
h_max = z(end,1)/a;

title('Density vs Time');
xlabel('Time t');
ylabel('density ASL (kg/m^3)');

subplot(2,2,3)

plot(t,z(:,2)./a,'w') 
title('Velocity vs Time');
xlabel('Time t');
ylabel('velocity (ft/s)');

subplot(2,2,4)
arrayfun(@alt_2_rho2,z(:,1));
F = Cd_brakes.*A_brakes_10k.*.5.*rho.* z(:,2).* z(:,2); %N
plot(t,F,'g') 
title('Force vs Time');
xlabel('Time t');
ylabel('Drag Force(N)');



