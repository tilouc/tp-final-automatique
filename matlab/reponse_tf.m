function y = reponse_tf(num, den, u, t)
a0 = den(1);
den = den / a0;
num = num / a0;
n = numel(den) - 1;
num = [zeros(1, n + 1 - numel(num)) num];
b0 = num(1);
A = [zeros(n-1,1) eye(n-1); -fliplr(den(2:end))];
B = [zeros(n-1,1); 1];
C = fliplr(num(2:end) - b0*den(2:end));
dt = t(2) - t(1);
M = expm([A B; zeros(1, n+1)] * dt);
Ad = M(1:n, 1:n);
Bd = M(1:n, n+1);
x = zeros(n, 1);
y = zeros(numel(t), 1);
for k = 1:numel(t)
    y(k) = C*x + b0*u(k);
    x = Ad*x + Bd*u(k);
end
end
