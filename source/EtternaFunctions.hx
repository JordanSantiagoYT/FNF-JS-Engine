package;

class EtternaFunctions
{
    // erf constants
    public static final a1 =  0.254829592;
    public static final a2 = -0.284496736;
    public static final a3 =  1.421413741;
    public static final a4 = -1.453152027;
    public static final a5 =  1.061405429;
    public static final p  =  0.3275911;

    public static function erf(x:Float):Float
    {
        // Save the sign of x
        var sign = 1;
        if (x < 0)
            sign = -1;
        x = Math.abs(x);
    
        // A&S formula 7.1.26
        final t = 1.0/(1.0 + p*x);
        final y = 1.0 - (((((a5*t + a4)*t) + a3)*t + a2)*t + a1)*t*Math.exp(-x*x);
    
        return sign*y;
    }

    public static function wife3(maxms:Float, ts:Float)
    {
        final max_points = 1.0;
        final miss_weight = -1.0; //mwahahahaha now missing won't put your accuracy to 0%!!!!!
        final ridic= 5 * ts;
        final max_boo_weight = 180 * ts;
        final ts_pow = 0.75;
        final zero = 65 * (Math.pow(ts,ts_pow));
        final dev = 22.7 * (Math.pow(ts,ts_pow));
    
        if (maxms <= ridic) // anything below this (judge scaled) threshold is counted as full pts
            return max_points;
        else if (maxms <= zero) // ma/pa region, exponential
                return max_points * erf((zero - maxms) / dev);
        else if (maxms <= max_boo_weight)// cb region, linear
            return (maxms - zero) * miss_weight / (max_boo_weight - zero);
        else
            return miss_weight;
    }

}