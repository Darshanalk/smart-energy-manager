% Smart Energy Manager - Prolog optimization rules

% Appliance directory: menu_item(Number, Name, Priority).
menu_item(1, 'Fridge', 1).
menu_item(2, 'Rice cooker', 1).
menu_item(3, 'Wifi router', 1).
menu_item(4, 'CCTV system', 1).
menu_item(5, 'Led lights', 2).
menu_item(6, 'Ceiling fan', 2).
menu_item(7, 'Laptop', 2).
menu_item(8, 'Mobile charging', 2).
menu_item(9, 'Electric car', 2).
menu_item(10, 'Television', 3).
menu_item(11, 'Washing machine', 3).
menu_item(12, 'Iron', 3).
menu_item(13, 'Microwave oven', 3).
menu_item(14, 'Blender', 3).
menu_item(15, 'Hair dryer', 3).
menu_item(16, 'Air conditioner', 3).
menu_item(17, 'Electric kettle', 3).
menu_item(18, 'Water heater', 3).
menu_item(19, 'Vacuum cleaner', 3).
menu_item(20, 'Water pump', 3).

% Peak hours use Sri Lanka time (UTC+05:30): 18:30 to 22:30.
check_limit(Limit, Mode) :-
    get_time(UtcTime),
    SriLankaTime is UtcTime + 19800,
    stamp_date_time(SriLankaTime, DateTime, 'UTC'),
    date_time_value(hour, DateTime, Hour),
    date_time_value(minute, DateTime, Minute),
    NowTime is Hour + Minute / 60,
    (   NowTime >= 18.5, NowTime =< 22.5
    ->  Limit = 2000, Mode = peak
    ;   Limit = 6900, Mode = normal
    ).

total_watts([], 0).
total_watts([appliance(_, Watts, _) | Rest], Total) :-
    total_watts(Rest, Remaining),
    Total is Watts + Remaining.

prepare_appliances([], []).
prepare_appliances([item(Name, Watts) | Rest],
                   [appliance(Name, Watts, Priority) | Prepared]) :-
    menu_item(_, Name, Priority),
    number(Watts),
    Watts > 0,
    prepare_appliances(Rest, Prepared).

% Select one appliance at the lowest importance (largest priority number).
select_lowest_priority(Appliances, Selected) :-
    findall(Priority-Appliance,
        ( member(Appliance, Appliances),
          Appliance = appliance(_, _, Priority)
        ),
        Pairs),
    keysort(Pairs, Sorted),
    last(Sorted, _-Selected).

% Remove optional appliances first until total load is within the limit.
optimize(Appliances, Limit, Running, TurnedOff) :-
    total_watts(Appliances, Total),
    (   Total =< Limit
    ->  Running = Appliances,
        TurnedOff = []
    ;   select_lowest_priority(Appliances, Lowest),
        select(Lowest, Appliances, Remaining),
        optimize(Remaining, Limit, Running, FurtherOff),
        TurnedOff = [Lowest | FurtherOff]
    ).

appliance_result(appliance(Name, Watts, _),
                 _{name:Name, watts:Watts}).

convert_results(Appliances, Results) :-
    maplist(appliance_result, Appliances, Results).

energy_result(Input, Result) :-
    prepare_appliances(Input, Appliances),
    check_limit(Limit, Mode),
    optimize(Appliances, Limit, Running, TurnedOff),
    total_watts(Appliances, OriginalTotal),
    total_watts(Running, FinalTotal),
    convert_results(Running, RunningResults),
    convert_results(TurnedOff, OffResults),
    ( FinalTotal =< Limit -> Status = safe ; Status = over_limit ),
    Result = _{
        mode:Mode,
        limit:Limit,
        original_total:OriginalTotal,
        final_total:FinalTotal,
        status:Status,
        running:RunningResults,
        turned_off:OffResults
    }.
