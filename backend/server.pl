:- use_module(library(http/thread_httpd)).
:- use_module(library(http/http_dispatch)).
:- use_module(library(http/http_json)).
:- use_module(library(http/http_cors)).

% Allow the GitHub Pages frontend to call this API.
:- set_setting(http:cors, ['https://darshanalk.github.io']).

:- consult('energy_manager.pl').

% Register ONE handler for both methods at this path.
% Separate handlers at the same path can shadow each other in SWI-Prolog.
:- http_handler(root(api/optimize), api_handler, [methods([post, options])]).
:- http_handler(root(health), health_handler, [method(get)]).

% Health-check endpoint.
health_handler(_Request) :-
    reply_json_dict(_{status:ok}).

% Dispatch POST and OPTIONS requests to their respective handlers.
api_handler(Request) :-
    (   memberchk(method(options), Request)
    ->  options_handler(Request)
    ;   memberchk(method(post), Request)
    ->  optimize_handler(Request)
    ;   throw(http_reply(method_not_allowed))
    ).

% Handle the browser's CORS preflight request.
options_handler(Request) :-
    cors_enable(Request, [methods([post]), headers([])]),
    format('Access-Control-Allow-Headers: Content-Type~n~n').

% Read JSON, validate the selected appliances, and return the Prolog result.
optimize_handler(Request) :-
    cors_enable,
    http_read_json_dict(Request, Input),
    (   get_dict(appliances, Input, Items),
        is_list(Items),
        maplist(json_to_item, Items, Appliances),
        energy_result(Appliances, Result)
    ->  reply_json_dict(Result)
    ;   throw(http_reply(bad_request('Invalid appliance data. Use known appliance names and positive wattage values.')))
    ).

json_to_item(Json, item(Name, Watts)) :-
    get_dict(name, Json, NameString),
    string(NameString),
    atom_string(Name, NameString),
    get_dict(watts, Json, Watts),
    number(Watts),
    Watts > 0,
    menu_item(_, Name, _).

server :-
    ( getenv('PORT', PortText) -> atom_number(PortText, Port) ; Port = 8080 ),
    http_server(http_dispatch, [port('0.0.0.0':Port), workers(4)]),
    thread_get_message(stop).

% The "main" initialization mode passes command-line arguments to main/1.
:- initialization(main, main).
main(_Argv) :-
    server.
