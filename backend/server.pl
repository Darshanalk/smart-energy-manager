:- use_module(library(http/thread_httpd)).
:- use_module(library(http/http_dispatch)).
:- use_module(library(http/http_json)).
:- use_module(library(http/http_cors)).

% Allow the GitHub Pages frontend to call this API.
:- set_setting(http:cors, ['https://darshanalk.github.io']).

:- consult('energy_manager.pl').

:- http_handler(root(api/optimize), optimize_handler, [method(post)]).
:- http_handler(root(api/optimize), options_handler, [method(options)]).
:- http_handler(root(health), health_handler, [method(get)]).

% Health-check endpoint.
health_handler(_Request) :-
    reply_json_dict(_{status:ok}).

% Handle the browser's CORS preflight request.
% Pass an empty header list to avoid SWI-Prolog's automatic header
% conversion, then explicitly allow the Content-Type request header.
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
