:- use_module(library(http/thread_httpd)).
:- use_module(library(http/http_dispatch)).
:- use_module(library(http/http_json)).
:- use_module(library(http/http_cors)).

:- consult('energy_manager.pl').

:- http_handler(root(api/optimize), optimize_handler, [method(post)]).
:- http_handler(root(api/optimize), options_handler, [method(options)]).

% Browser preflight request.
options_handler(Request) :-
    cors_enable(Request, [methods([post, options]), headers(['content-type'])]),
    format('Content-type: text/plain~n~n').

optimize_handler(Request) :-
    cors_enable(Request, [methods([post, options]), headers(['content-type'])]),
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
    http_server(http_dispatch, [port(Port), workers(4)]).

:- initialization(main, main).
main :- server.
