import 'dart:convert';
import 'model.dart';

const catalogVersion = 1;
// Stable IDs: never rename or reuse. Generic catalog only; no personal history.
final List<Json> starterCatalog = rows(jsonDecode(r'''
[
{"id":"lat","name":"Latzug","type":"Kabelzug","primary":["Rücken"],"secondary":["Bizeps"],"primaryDetails":["Latissimus"],"secondaryDetails":[],"aliases":["Latziehen"],"activity":"Kraft","notes":"","settings":""},
{"id":"bench","name":"Bankdrücken","type":"Langhantel","primary":["Brust"],"secondary":["Trizeps","Schultern"],"primaryDetails":["Mittlere Brust"],"secondaryDetails":["Vorderer Deltamuskel"],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"legpress","name":"Beinpresse","type":"Maschine","primary":["Quadrizeps","Gesäß"],"secondary":["Beinbeuger"],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"row","name":"Rudern am Kabel","type":"Kabelzug","primary":["Rücken"],"secondary":["Bizeps"],"primaryDetails":["Oberer Rücken"],"secondaryDetails":[],"aliases":["Sitzendes Kabelrudern"],"activity":"Kraft","notes":"","settings":""},
{"id":"curl","name":"Bizepscurls","type":"Kurzhantel","primary":["Bizeps"],"secondary":["Unterarme"],"primaryDetails":[],"secondaryDetails":[],"aliases":["Kurzhantel-Curls"],"activity":"Kraft","notes":"","settings":""},
{"id":"press","name":"Schulterdrücken","type":"Maschine","primary":["Schultern"],"secondary":["Trizeps"],"primaryDetails":["Vorderer Deltamuskel"],"secondaryDetails":[],"aliases":["Schulterdrücken mit Maschine"],"activity":"Kraft","notes":"","settings":""},
{"id":"extension","name":"Beinstrecker","type":"Maschine","primary":["Quadrizeps"],"secondary":[],"primaryDetails":[],"secondaryDetails":[],"aliases":["Beinstrecken"],"activity":"Kraft","notes":"","settings":""},
{"id":"legcurl","name":"Beinbeuger","type":"Maschine","primary":["Beinbeuger"],"secondary":[],"primaryDetails":[],"secondaryDetails":[],"aliases":["Beinbizeps"],"activity":"Kraft","notes":"","settings":""},
{"id":"triceps","name":"Trizepsdrücken","type":"Kabelzug","primary":["Trizeps"],"secondary":[],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"calf","name":"Wadenheben","type":"Maschine","primary":["Waden"],"secondary":[],"primaryDetails":[],"secondaryDetails":[],"aliases":["Wadenheben mit Maschine"],"activity":"Kraft","notes":"","settings":""},
{"id":"crunch","name":"Crunch","type":"Körpergewicht","primary":["Bauch"],"secondary":[],"primaryDetails":["Bauchmuskeln"],"secondaryDetails":[],"aliases":["Crunches"],"activity":"Kraft","notes":"","settings":""},
{"id":"double-kettlebell-snatch-lunge","name":"Doppel-Kettlebell-Reißen mit Ausfallschritt","type":"Sonstiges","primary":["Gesäß","Quadrizeps","Schultern"],"secondary":["Beinbeuger","Bauch"],"primaryDetails":["Vorderer Deltamuskel"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","equipmentDetail":"Kettlebell","notes":"","settings":""},
{"id":"double-kettlebell-split-jerk","name":"Doppelter Kettlebell Split Jerk","type":"Sonstiges","primary":["Schultern","Quadrizeps"],"secondary":["Trizeps","Gesäß","Bauch"],"primaryDetails":["Vorderer Deltamuskel"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","equipmentDetail":"Kettlebell","notes":"","settings":""},
{"id":"double-kettlebell-swing-snatch","name":"Doppelter Kettlebell Swing Snatch","type":"Sonstiges","primary":["Gesäß","Beinbeuger"],"secondary":["Schultern","Rücken","Bauch"],"primaryDetails":[],"secondaryDetails":["Vorderer Deltamuskel"],"aliases":[],"activity":"Kraft","equipmentDetail":"Kettlebell","notes":"","settings":""},
{"id":"downward-dog","name":"Downward Dog","type":"Körpergewicht","primary":["Beinbeuger","Waden"],"secondary":["Schultern"],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Mobilität","notes":"","settings":""},
{"id":"downward-dog-leg-raise","name":"Downward Dog Beinheben","type":"Körpergewicht","primary":["Beinbeuger","Gesäß"],"secondary":["Schultern","Bauch"],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Mobilität","notes":"","settings":""},
{"id":"downward-dog-child","name":"Downward Dog zur Kindspose","type":"Körpergewicht","primary":["Beinbeuger","Rücken"],"secondary":["Schultern"],"primaryDetails":[],"secondaryDetails":["Latissimus"],"aliases":[],"activity":"Mobilität","notes":"","settings":""},
{"id":"dragon-flag","name":"Drachenflagge","type":"Körpergewicht","primary":["Bauch"],"secondary":["Rücken"],"primaryDetails":["Bauchmuskeln"],"secondaryDetails":["Latissimus"],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"three-legged-dog","name":"Dreibeiniger Downward Dog","type":"Körpergewicht","primary":["Beinbeuger","Gesäß"],"secondary":["Schultern"],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Mobilität","notes":"","settings":""},
{"id":"lizard-pose","name":"Echsen-Pose","type":"Körpergewicht","primary":["Beinbeuger"],"secondary":["Gesäß"],"primaryDetails":[],"secondaryDetails":["Adduktoren"],"aliases":[],"activity":"Mobilität","notes":"","settings":""},
{"id":"smith-seated-shoulder-press","name":"Sitzendes Smith Maschine Schulterdrücken","type":"Maschine","primary":["Schultern"],"secondary":["Trizeps"],"primaryDetails":["Vorderer Deltamuskel"],"secondaryDetails":["Mittlerer Deltamuskel"],"aliases":[],"activity":"Kraft","equipmentDetail":"Smith-Maschine","notes":"","settings":""},
{"id":"t-bar-row","name":"T-Bar Ruderzug","type":"Langhantel","primary":["Rücken"],"secondary":["Bizeps","Schultern"],"primaryDetails":["Oberer Rücken"],"secondaryDetails":["Latissimus","Hintere Schulter"],"aliases":[],"activity":"Kraft","equipmentDetail":"Landmine","notes":"","settings":""},
{"id":"dumbbell-bench-press","name":"Bankdrücken mit Kurzhanteln","type":"Kurzhantel","primary":["Brust"],"secondary":["Schultern","Trizeps"],"primaryDetails":["Mittlere Brust"],"secondaryDetails":["Vorderer Deltamuskel"],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"captains-chair-leg-raise","name":"Beinheben am Kapitänsstuhl","type":"Körpergewicht","primary":["Bauch"],"secondary":["Quadrizeps"],"primaryDetails":["Bauchmuskeln"],"secondaryDetails":[],"aliases":["Beinheben an der Kapitänsstuhl"],"activity":"Kraft","notes":"","settings":""},
{"id":"chest-press","name":"Brustdrücken","type":"Maschine","primary":["Brust"],"secondary":["Schultern","Trizeps"],"primaryDetails":["Mittlere Brust"],"secondaryDetails":["Vorderer Deltamuskel"],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"hip-adduction","name":"Hüftadduktion","type":"Maschine","primary":[],"secondary":[],"primaryDetails":["Adduktoren"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"iso-lateral-bench-press","name":"Iso-laterales Bankdrücken","type":"Maschine","primary":["Brust"],"secondary":["Schultern","Trizeps"],"primaryDetails":["Mittlere Brust"],"secondaryDetails":["Vorderer Deltamuskel"],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"barbell-floor-press","name":"Bodenpressen","type":"Langhantel","primary":["Brust"],"secondary":["Trizeps","Schultern"],"primaryDetails":["Mittlere Brust"],"secondaryDetails":["Vorderer Deltamuskel"],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"archer-pushup","name":"Bogenschütze-Liegestütze","type":"Körpergewicht","primary":["Brust"],"secondary":["Schultern","Trizeps"],"primaryDetails":["Mittlere Brust"],"secondaryDetails":["Vorderer Deltamuskel"],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"box-squat","name":"Box Knee Bend","type":"Langhantel","primary":["Quadrizeps","Gesäß"],"secondary":["Beinbeuger","Bauch"],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"wide-grip-seated-cable-row","name":"Breitgriff Sitzendes Kabelrudern","type":"Kabelzug","primary":["Rücken"],"secondary":["Bizeps","Schultern"],"primaryDetails":["Oberer Rücken"],"secondaryDetails":["Hintere Schulter","Latissimus"],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"wide-grip-pushup","name":"Breitgriff-Liegestütze","type":"Körpergewicht","primary":["Brust"],"secondary":["Schultern","Trizeps"],"primaryDetails":["Mittlere Brust"],"secondaryDetails":["Vorderer Deltamuskel"],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"chest-supported-dumbbell-shrug","name":"Brustgestütztes Kurzhantel-Zucken","type":"Kurzhantel","primary":["Rücken"],"secondary":[],"primaryDetails":["Trapezmuskeln"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"chest-supported-db-row","name":"Brustunterstütztes Kurzhantel-Rudern","type":"Kurzhantel","primary":["Rücken"],"secondary":["Bizeps","Schultern"],"primaryDetails":["Oberer Rücken"],"secondaryDetails":["Hintere Schulter","Latissimus"],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"bulgarian-split-squat","name":"Bulgarischer Ausfallschritt","type":"Kurzhantel","primary":["Quadrizeps","Gesäß"],"secondary":["Beinbeuger","Bauch"],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"clamshell","name":"Clamshells","type":"Körpergewicht","primary":["Gesäß"],"secondary":[],"primaryDetails":["Abduktoren"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"lying-leg-raise","name":"Beinheben im Liegen","type":"Körpergewicht","primary":["Bauch"],"secondary":["Quadrizeps"],"primaryDetails":["Bauchmuskeln"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"leg-swings","name":"Beinschwingen vor und zurück","type":"Körpergewicht","primary":["Beinbeuger"],"secondary":["Quadrizeps","Gesäß"],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Mobilität","notes":"","settings":""},
{"id":"mountain-pose","name":"Berghaltung","type":"Körpergewicht","primary":["Quadrizeps"],"secondary":["Bauch"],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Mobilität","notes":"","settings":""},
{"id":"mountain-climber","name":"Bergsteiger","type":"Körpergewicht","primary":["Bauch"],"secondary":["Quadrizeps","Schultern"],"primaryDetails":["Bauchmuskeln"],"secondaryDetails":["Vorderer Deltamuskel"],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"worlds-greatest-stretch","name":"Beste Dehnübung der Welt","type":"Körpergewicht","primary":["Beinbeuger","Gesäß"],"secondary":["Rücken"],"primaryDetails":[],"secondaryDetails":["Unterer Rücken","Adduktoren"],"aliases":[],"activity":"Mobilität","notes":"","settings":""},
{"id":"bird-dog-hold","name":"Bird-Dog-Halt","type":"Körpergewicht","primary":["Bauch","Rücken"],"secondary":["Gesäß"],"primaryDetails":["Bauchmuskeln","Unterer Rücken"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"floor-hip-abduction","name":"Bodenhüftabduktion","type":"Körpergewicht","primary":["Gesäß"],"secondary":[],"primaryDetails":["Abduktoren"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"floor-hip-extension","name":"Bodenhüftstreckung","type":"Körpergewicht","primary":["Gesäß"],"secondary":["Beinbeuger"],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"band-assisted-pullup","name":"Bänder unterstützte Klimmzüge","type":"Sonstiges","primary":["Rücken"],"secondary":["Bizeps","Unterarme"],"primaryDetails":["Latissimus"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","equipmentDetail":"Widerstandsband","notes":"","settings":""},
{"id":"bench-dips","name":"Bank Dips","type":"Körpergewicht","primary":["Trizeps"],"secondary":["Brust","Schultern"],"primaryDetails":[],"secondaryDetails":["Vorderer Deltamuskel"],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"pin-press","name":"Bank-Pin-Presse","type":"Langhantel","primary":["Brust"],"secondary":["Trizeps","Schultern"],"primaryDetails":["Mittlere Brust"],"secondaryDetails":["Vorderer Deltamuskel"],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"wide-grip-bench-press","name":"Bankdrücken mit weitem Griff","type":"Langhantel","primary":["Brust"],"secondary":["Schultern","Trizeps"],"primaryDetails":["Mittlere Brust"],"secondaryDetails":["Vorderer Deltamuskel"],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"seal-row","name":"Bankziehen","type":"Langhantel","primary":["Rücken"],"secondary":["Bizeps","Schultern"],"primaryDetails":["Oberer Rücken"],"secondaryDetails":["Hintere Schulter"],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"bear-crawl","name":"Bärenkrabbeln","type":"Körpergewicht","primary":["Bauch","Schultern"],"secondary":["Quadrizeps","Trizeps"],"primaryDetails":["Bauchmuskeln"],"secondaryDetails":["Vorderer Deltamuskel"],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"overhead-leg-calf-stretch","name":"Bein-über-Kopf-Wadenstreckung","type":"Körpergewicht","primary":["Waden","Beinbeuger"],"secondary":[],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Mobilität","notes":"","settings":""},
{"id":"legs-up-wall","name":"Beine an die Wand","type":"Körpergewicht","primary":["Beinbeuger"],"secondary":[],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Mobilität","notes":"","settings":""},
{"id":"one-arm-dumbbell-row","name":"Kurzhantelrudern","type":"Kurzhantel","primary":["Rücken"],"secondary":["Bizeps","Schultern"],"primaryDetails":["Oberer Rücken","Latissimus"],"secondaryDetails":["Hintere Schulter"],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"neutral-grip-lat-pulldown","name":"Neutralgriff-Lat-Zug","type":"Kabelzug","primary":["Rücken"],"secondary":["Bizeps","Unterarme"],"primaryDetails":["Latissimus"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"smith-incline-bench","name":"Smith Machine Schrägbankdrücken","type":"Maschine","primary":["Brust"],"secondary":["Schultern","Trizeps"],"primaryDetails":["Obere Brust"],"secondaryDetails":["Vorderer Deltamuskel"],"aliases":[],"activity":"Kraft","equipmentDetail":"Smith-Maschine","notes":"","settings":""},
{"id":"bent-over-db-row","name":"Vorgebeugtes Kurzhantel-Rudern","type":"Kurzhantel","primary":["Rücken"],"secondary":["Bizeps","Schultern"],"primaryDetails":["Oberer Rücken"],"secondaryDetails":["Hintere Schulter","Latissimus"],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"cheat-curl","name":"Cheat-Curl","type":"Langhantel","primary":["Bizeps"],"secondary":["Unterarme","Schultern"],"primaryDetails":[],"secondaryDetails":["Vorderer Deltamuskel"],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"one-arm-cable-front-raise","name":"Einarmiges Kabel Frontheben","type":"Kabelzug","primary":["Schultern"],"secondary":[],"primaryDetails":["Vorderer Deltamuskel"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"one-arm-cable-biceps-curl","name":"Einarmiges Kabel-Bizepscurl","type":"Kabelzug","primary":["Bizeps"],"secondary":["Unterarme"],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"hanging-knee-raise","name":"Hängendes Knieheben","type":"Körpergewicht","primary":["Bauch"],"secondary":["Quadrizeps"],"primaryDetails":["Bauchmuskeln"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"close-grip-pulldown","name":"Latzug mit engem Griff","type":"Kabelzug","primary":["Rücken"],"secondary":["Bizeps","Unterarme"],"primaryDetails":["Latissimus"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"archer-pullup","name":"Archer-Klimmzüge","type":"Körpergewicht","primary":["Rücken"],"secondary":["Bizeps","Unterarme"],"primaryDetails":["Latissimus"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"arm-circles","name":"Armkreisen","type":"Körpergewicht","primary":["Schultern"],"secondary":[],"primaryDetails":["Vorderer Deltamuskel","Mittlerer Deltamuskel","Hintere Schulter"],"secondaryDetails":[],"aliases":[],"activity":"Mobilität","notes":"","settings":""},
{"id":"arnold-press","name":"Arnold-Drücken","type":"Kurzhantel","primary":["Schultern"],"secondary":["Trizeps"],"primaryDetails":["Vorderer Deltamuskel","Mittlerer Deltamuskel"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"assisted-dips","name":"Assistierte Dips","type":"Maschine","primary":["Trizeps"],"secondary":["Brust","Schultern"],"primaryDetails":[],"secondaryDetails":["Vorderer Deltamuskel"],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"upright-row","name":"Aufrechtes Rudern","type":"Langhantel","primary":["Rücken","Schultern"],"secondary":["Bizeps"],"primaryDetails":["Trapezmuskeln","Mittlerer Deltamuskel"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"lunge","name":"Ausfallschritt","type":"Körpergewicht","primary":["Quadrizeps","Gesäß"],"secondary":["Beinbeuger","Bauch"],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"band-pull-apart","name":"Band auseinanderziehen","type":"Sonstiges","primary":["Schultern","Rücken"],"secondary":[],"primaryDetails":["Hintere Schulter","Oberer Rücken"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","equipmentDetail":"Widerstandsband","notes":"","settings":""},
{"id":"bodyweight-triceps-extension","name":"Eigengewicht Trizepsstreckung","type":"Körpergewicht","primary":["Trizeps"],"secondary":["Bauch","Schultern"],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"bodyweight-squat","name":"Eigengewichtskniebeuge","type":"Körpergewicht","primary":["Quadrizeps","Gesäß"],"secondary":["Beinbeuger","Bauch"],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"one-arm-kettlebell-curl","name":"Einarmige Kettlebell-Bizeps-Curl","type":"Sonstiges","primary":["Bizeps"],"secondary":["Unterarme"],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Kraft","equipmentDetail":"Kettlebell","notes":"","settings":""},
{"id":"one-arm-kettlebell-front-squat","name":"Einarmige Kettlebell-Frontkniebeuge","type":"Sonstiges","primary":["Quadrizeps","Gesäß"],"secondary":["Bauch","Beinbeuger"],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Kraft","equipmentDetail":"Kettlebell","notes":"","settings":""},
{"id":"one-arm-kettlebell-shoulder-press","name":"Einarmige Kettlebell-Schulterpresse","type":"Sonstiges","primary":["Schultern"],"secondary":["Trizeps","Bauch"],"primaryDetails":["Vorderer Deltamuskel"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","equipmentDetail":"Kettlebell","notes":"","settings":""},
{"id":"one-arm-pullup","name":"Einarmige Klimmzüge","type":"Körpergewicht","primary":["Rücken"],"secondary":["Bizeps","Unterarme"],"primaryDetails":["Latissimus"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"one-arm-pushup","name":"Einarmige Liegestütze","type":"Körpergewicht","primary":["Brust"],"secondary":["Trizeps","Schultern","Bauch"],"primaryDetails":["Mittlere Brust"],"secondaryDetails":["Vorderer Deltamuskel"],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"one-arm-machine-reverse-fly","name":"Einarmige Reverse Flys an der Maschine","type":"Maschine","primary":["Schultern"],"secondary":["Rücken"],"primaryDetails":["Hintere Schulter"],"secondaryDetails":["Oberer Rücken"],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"kettlebell-russian-twist","name":"Kettlebell Russischer Twist","type":"Sonstiges","primary":["Bauch"],"secondary":[],"primaryDetails":["Schrägbauchmuskeln"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","equipmentDetail":"Kettlebell","notes":"","settings":""},
{"id":"dumbbell-side-bend","name":"Kurzhantel-Seitbeuge","type":"Kurzhantel","primary":["Bauch"],"secondary":[],"primaryDetails":["Schrägbauchmuskeln"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"barbell-shrugs","name":"Langhantel-Shrugs","type":"Langhantel","primary":["Rücken"],"secondary":["Unterarme"],"primaryDetails":["Trapezmuskeln"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"ez-bar-lying-triceps-extension","name":"Liegende Trizepsstreckung mit SZ-Stange","type":"Langhantel","primary":["Trizeps"],"secondary":[],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Kraft","equipmentDetail":"SZ-Stange","notes":"","settings":""},
{"id":"pushups","name":"Liegestütze","type":"Körpergewicht","primary":["Brust"],"secondary":["Schultern","Trizeps"],"primaryDetails":["Mittlere Brust"],"secondaryDetails":["Vorderer Deltamuskel"],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"decline-situp","name":"Negativ-Sit-up","type":"Körpergewicht","primary":["Bauch"],"secondary":[],"primaryDetails":["Bauchmuskeln"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"seated-overhead-triceps-extension","name":"Trizeps-Extension","type":"Kurzhantel","primary":["Trizeps"],"secondary":["Schultern"],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"assisted-pullup","name":"Unterstützte Klimmzüge","type":"Maschine","primary":["Rücken"],"secondary":["Bizeps","Unterarme"],"primaryDetails":["Latissimus"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"ab-wheel-rollout","name":"Ab Wheel Rollout","type":"Sonstiges","primary":["Bauch"],"secondary":["Schultern","Rücken"],"primaryDetails":["Bauchmuskeln"],"secondaryDetails":["Latissimus"],"aliases":[],"activity":"Kraft","equipmentDetail":"Ab Wheel","notes":"","settings":""},
{"id":"decline-pike-pushup","name":"Abstiegs-Pike-Liegestütze","type":"Körpergewicht","primary":["Schultern"],"secondary":["Trizeps"],"primaryDetails":["Vorderer Deltamuskel"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"alternating-kb-swing","name":"Abwechselnder Arm Kettlebell Swing","type":"Sonstiges","primary":["Gesäß","Beinbeuger"],"secondary":["Rücken","Bauch","Unterarme"],"primaryDetails":[],"secondaryDetails":["Unterer Rücken"],"aliases":[],"activity":"Kraft","equipmentDetail":"Kettlebell","notes":"","settings":""},
{"id":"eight-angle-pose","name":"Acht-Winkel-Pose","type":"Körpergewicht","primary":["Trizeps","Bauch"],"secondary":["Schultern"],"primaryDetails":[],"secondaryDetails":["Vorderer Deltamuskel"],"aliases":[],"activity":"Mobilität","notes":"","settings":""},
{"id":"eagle-arms","name":"Adlerarme","type":"Körpergewicht","primary":["Schultern"],"secondary":["Rücken"],"primaryDetails":["Hintere Schulter"],"secondaryDetails":["Oberer Rücken"],"aliases":[],"activity":"Mobilität","notes":"","settings":""},
{"id":"eagle-pose","name":"Adlerpose","type":"Körpergewicht","primary":["Gesäß","Quadrizeps"],"secondary":["Schultern"],"primaryDetails":["Abduktoren"],"secondaryDetails":["Hintere Schulter"],"aliases":[],"activity":"Mobilität","notes":"","settings":""},
{"id":"decline-crunch","name":"Negativer Crunch","type":"Körpergewicht","primary":["Bauch"],"secondary":[],"primaryDetails":["Bauchmuskeln"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"decline-bench-press","name":"Negatives Bankdrücken","type":"Langhantel","primary":["Brust"],"secondary":["Trizeps","Schultern"],"primaryDetails":["Untere Brust"],"secondaryDetails":["Vorderer Deltamuskel"],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"pallof-press","name":"Palloff Press","type":"Kabelzug","primary":["Bauch"],"secondary":["Schultern"],"primaryDetails":["Schrägbauchmuskeln"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"cycling","name":"Radfahren","type":"Sonstiges","primary":["Quadrizeps","Gesäß"],"secondary":["Beinbeuger","Waden"],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Cardio","equipmentDetail":"Fahrrad","notes":"","settings":""},
{"id":"russian-twist","name":"Russischer Twist","type":"Körpergewicht","primary":["Bauch"],"secondary":[],"primaryDetails":["Schrägbauchmuskeln"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"incline-hammer-curl","name":"Schrägbank Hammer Curls","type":"Kurzhantel","primary":["Bizeps"],"secondary":["Unterarme"],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"rope-crunch","name":"Seil-Crunch","type":"Kabelzug","primary":["Bauch"],"secondary":[],"primaryDetails":["Bauchmuskeln"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"cable-hammer-curl","name":"Seilzug-Hammer-Curl","type":"Kabelzug","primary":["Bizeps"],"secondary":["Unterarme"],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"american-football","name":"American Football","type":"Sonstiges","primary":["Ganzkörper"],"secondary":[],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Sport","notes":"","settings":""},
{"id":"badminton","name":"Badminton","type":"Sonstiges","primary":["Ganzkörper"],"secondary":[],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Sport","notes":"","settings":""},
{"id":"machine-incline-bench","name":"Schrägbankdrücken an der Maschine","type":"Maschine","primary":["Brust"],"secondary":["Schultern","Trizeps"],"primaryDetails":["Obere Brust"],"secondaryDetails":["Vorderer Deltamuskel"],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"hack-squat","name":"Hack-Squat","type":"Maschine","primary":["Quadrizeps"],"secondary":["Gesäß","Beinbeuger"],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"lying-leg-curl","name":"Liegende Beinbeuger","type":"Maschine","primary":["Beinbeuger"],"secondary":["Waden"],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"seated-machine-crunch","name":"Maschine sitzender Crunch","type":"Maschine","primary":["Bauch"],"secondary":[],"primaryDetails":["Bauchmuskeln"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"machine-chest-fly","name":"Maschinen-Brustfly","type":"Maschine","primary":["Brust"],"secondary":["Schultern"],"primaryDetails":["Mittlere Brust"],"secondaryDetails":["Vorderer Deltamuskel"],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"single-leg-press","name":"Einbeinige Beinpresse","type":"Maschine","primary":["Quadrizeps","Gesäß"],"secondary":["Beinbeuger"],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"single-leg-extension","name":"Einbeinige Beinstreckung","type":"Maschine","primary":["Quadrizeps"],"secondary":[],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"single-leg-glute-bridge","name":"Einbeinige Glute Bridge","type":"Körpergewicht","primary":["Gesäß"],"secondary":["Beinbeuger","Bauch"],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"single-leg-squat","name":"Einbeinige Kniebeuge","type":"Körpergewicht","primary":["Quadrizeps","Gesäß"],"secondary":["Beinbeuger","Bauch"],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"single-leg-seated-leg-curl","name":"Einbeinige sitzende Beinbeugemaschine","type":"Maschine","primary":["Beinbeuger"],"secondary":["Waden"],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"single-leg-seated-calf","name":"Einbeinige sitzende Wadenheber","type":"Maschine","primary":["Waden"],"secondary":[],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"single-leg-deadlift","name":"Einbeiniger Kreuzheben","type":"Kurzhantel","primary":["Beinbeuger","Gesäß"],"secondary":["Rücken","Bauch"],"primaryDetails":[],"secondaryDetails":["Unterer Rücken"],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"single-leg-lying-leg-curl","name":"Einbeiniger liegender Beinbeuger","type":"Maschine","primary":["Beinbeuger"],"secondary":["Waden"],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"half-kneeling-one-arm-lat-pulldown","name":"Einarmiger Latzug im halben Kniestand","type":"Kabelzug","primary":["Rücken"],"secondary":["Bizeps","Bauch"],"primaryDetails":["Latissimus"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"one-arm-pulldown","name":"Einarmiger Pulldown","type":"Kabelzug","primary":["Rücken"],"secondary":["Bizeps"],"primaryDetails":["Latissimus"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"one-arm-triceps-pushdown","name":"Einarmiger Trizepsdrück","type":"Kabelzug","primary":["Trizeps"],"secondary":[],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"one-arm-cable-reverse-fly","name":"Einarmiges Kabel-Rückwärtsfliegen","type":"Kabelzug","primary":["Schultern"],"secondary":["Rücken"],"primaryDetails":["Hintere Schulter"],"secondaryDetails":["Oberer Rücken"],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"kb-bridge-floor-press","name":"Einarmiges Kettlebell Floor Press in der Glute Bridge","type":"Sonstiges","primary":["Brust","Gesäß"],"secondary":["Trizeps","Schultern","Bauch"],"primaryDetails":["Mittlere Brust"],"secondaryDetails":["Vorderer Deltamuskel"],"aliases":[],"activity":"Kraft","equipmentDetail":"Kettlebell","notes":"","settings":""},
{"id":"one-arm-kb-row","name":"Einarmiges Kettlebell Rudern","type":"Sonstiges","primary":["Rücken"],"secondary":["Bizeps","Schultern"],"primaryDetails":["Oberer Rücken"],"secondaryDetails":["Latissimus","Hintere Schulter"],"aliases":[],"activity":"Kraft","equipmentDetail":"Kettlebell","notes":"","settings":""},
{"id":"one-arm-landmine-press","name":"Einarmiges Landmine-Drücken","type":"Langhantel","primary":["Schultern"],"secondary":["Brust","Trizeps","Bauch"],"primaryDetails":["Vorderer Deltamuskel"],"secondaryDetails":["Obere Brust"],"aliases":[],"activity":"Kraft","equipmentDetail":"Landmine","notes":"","settings":""},
{"id":"one-arm-seated-cable-row","name":"Einarmiges Sitzkabelrudern","type":"Kabelzug","primary":["Rücken"],"secondary":["Bizeps","Schultern"],"primaryDetails":["Oberer Rücken"],"secondaryDetails":["Hintere Schulter","Latissimus"],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"clean","name":"Clean","type":"Langhantel","primary":["Quadrizeps","Gesäß"],"secondary":["Rücken","Beinbeuger","Schultern"],"primaryDetails":[],"secondaryDetails":["Trapezmuskeln"],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"couch-stretch","name":"Couch-Stretch","type":"Körpergewicht","primary":["Quadrizeps"],"secondary":[],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Mobilität","notes":"","settings":""},
{"id":"dead-hang","name":"Dead Hang","type":"Körpergewicht","primary":["Unterarme"],"secondary":["Rücken"],"primaryDetails":[],"secondaryDetails":["Latissimus","Oberer Rücken"],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"decline-pushup","name":"Decline-Liegestütz","type":"Körpergewicht","primary":["Brust"],"secondary":["Schultern","Trizeps"],"primaryDetails":["Obere Brust"],"secondaryDetails":["Vorderer Deltamuskel"],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"deficit-deadlift","name":"Defizit-Kreuzheben","type":"Langhantel","primary":["Beinbeuger","Gesäß"],"secondary":["Quadrizeps","Rücken","Unterarme"],"primaryDetails":[],"secondaryDetails":["Unterer Rücken"],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"deficit-pushup","name":"Defizit-Liegestütze","type":"Körpergewicht","primary":["Brust"],"secondary":["Schultern","Trizeps"],"primaryDetails":["Mittlere Brust"],"secondaryDetails":["Vorderer Deltamuskel"],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"diagonal-bend-pose","name":"Diagonale Biegungshaltung","type":"Körpergewicht","primary":["Bauch"],"secondary":["Rücken"],"primaryDetails":["Schrägbauchmuskeln"],"secondaryDetails":[],"aliases":[],"activity":"Mobilität","notes":"","settings":""},
{"id":"diamond-pushup","name":"Diamant Liegestütze","type":"Körpergewicht","primary":["Trizeps","Brust"],"secondary":["Schultern"],"primaryDetails":["Mittlere Brust"],"secondaryDetails":["Vorderer Deltamuskel"],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"one-arm-hammer-curl","name":"Einarmiger Hammer Curl","type":"Kurzhantel","primary":["Bizeps"],"secondary":["Unterarme"],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"one-arm-kb-floor-press","name":"Einarmiger Kettlebell Floor Press","type":"Sonstiges","primary":["Brust"],"secondary":["Schultern","Trizeps"],"primaryDetails":["Mittlere Brust"],"secondaryDetails":["Vorderer Deltamuskel"],"aliases":[],"activity":"Kraft","equipmentDetail":"Kettlebell","notes":"","settings":""},
{"id":"one-arm-kb-push-press","name":"Einarmiger Kettlebell Push Press","type":"Sonstiges","primary":["Schultern","Quadrizeps","Gesäß"],"secondary":["Trizeps","Bauch"],"primaryDetails":["Vorderer Deltamuskel"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","equipmentDetail":"Kettlebell","notes":"","settings":""},
{"id":"one-arm-kb-swing","name":"Einarmiger Kettlebell Swing","type":"Sonstiges","primary":["Gesäß","Beinbeuger"],"secondary":["Rücken","Unterarme","Bauch"],"primaryDetails":[],"secondaryDetails":["Unterer Rücken"],"aliases":[],"activity":"Kraft","equipmentDetail":"Kettlebell","notes":"","settings":""},
{"id":"one-arm-preacher-curl","name":"Einarmiger Kurzhantel-Prediger-Curl","type":"Kurzhantel","primary":["Bizeps"],"secondary":["Unterarme"],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"one-arm-lat-pulldown","name":"Einarmiger Latzug","type":"Kabelzug","primary":["Rücken"],"secondary":["Bizeps"],"primaryDetails":["Latissimus"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"dips","name":"Dips","type":"Körpergewicht","primary":["Trizeps","Brust"],"secondary":["Schultern"],"primaryDetails":["Untere Brust"],"secondaryDetails":["Vorderer Deltamuskel"],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"donkey-calf-raise","name":"Donkey-Wadenheben","type":"Maschine","primary":["Waden"],"secondary":[],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"double-crunch","name":"Doppel-Crunches","type":"Körpergewicht","primary":["Bauch"],"secondary":[],"primaryDetails":["Bauchmuskeln"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"double-kb-military-press","name":"Doppel-Kettlebell Militärpresse","type":"Sonstiges","primary":["Schultern"],"secondary":["Trizeps","Bauch"],"primaryDetails":["Vorderer Deltamuskel"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","equipmentDetail":"Kettlebell","notes":"","settings":""},
{"id":"double-kb-row","name":"Doppel-Kettlebell Rudern","type":"Sonstiges","primary":["Rücken"],"secondary":["Bizeps","Schultern"],"primaryDetails":["Oberer Rücken"],"secondaryDetails":["Hintere Schulter","Latissimus"],"aliases":[],"activity":"Kraft","equipmentDetail":"Kettlebell","notes":"","settings":""},
{"id":"double-kb-dead-clean","name":"Doppel-Kettlebell-Dead Clean","type":"Sonstiges","primary":["Quadrizeps","Gesäß"],"secondary":["Beinbeuger","Rücken","Schultern"],"primaryDetails":[],"secondaryDetails":["Trapezmuskeln"],"aliases":[],"activity":"Kraft","equipmentDetail":"Kettlebell","notes":"","settings":""},
{"id":"cable-biceps-curl","name":"Kabel-Bizepscurl","type":"Kabelzug","primary":["Bizeps"],"secondary":["Unterarme"],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"machine-reverse-fly","name":"Reverse Flys an der Maschine","type":"Maschine","primary":["Schultern"],"secondary":["Rücken"],"primaryDetails":["Hintere Schulter"],"secondaryDetails":["Oberer Rücken"],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"cable-lateral-raise","name":"Kabel-Seitheben","type":"Kabelzug","primary":["Schultern"],"secondary":[],"primaryDetails":["Mittlerer Deltamuskel"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"cable-overhead-triceps-extension","name":"Kabel-Trizepsstrecken über Kopf","type":"Kabelzug","primary":["Trizeps"],"secondary":[],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"reverse-grip-row","name":"Rudern mit umgekehrtem Griff","type":"Langhantel","primary":["Rücken"],"secondary":["Bizeps"],"primaryDetails":["Oberer Rücken","Latissimus"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"rope-triceps-pushdown","name":"Trizeps-Seil-Drücken","type":"Kabelzug","primary":["Trizeps"],"secondary":["Unterarme"],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"hanging-leg-raise","name":"Hängendes Beinheben","type":"Körpergewicht","primary":["Bauch"],"secondary":["Quadrizeps","Unterarme"],"primaryDetails":["Bauchmuskeln"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"barbell-curls","name":"Langhantel-Curls","type":"Langhantel","primary":["Bizeps"],"secondary":["Unterarme"],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"incline-bench-press","name":"Schrägbankdrücken","type":"Langhantel","primary":["Brust"],"secondary":["Schultern","Trizeps"],"primaryDetails":["Obere Brust"],"secondaryDetails":["Vorderer Deltamuskel"],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"machine-biceps-curl","name":"Maschinen-Bizeps-Curl","type":"Maschine","primary":["Bizeps"],"secondary":["Unterarme"],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"pullups","name":"Klimmzüge","type":"Körpergewicht","primary":["Rücken"],"secondary":["Bizeps","Unterarme"],"primaryDetails":["Latissimus"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"machine-lateral-raise","name":"Maschinen-Seitheben","type":"Maschine","primary":["Schultern"],"secondary":[],"primaryDetails":["Mittlerer Deltamuskel"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"back-extension","name":"Rückenstreckung","type":"Körpergewicht","primary":["Rücken"],"secondary":["Gesäß","Beinbeuger"],"primaryDetails":["Unterer Rücken"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"abcoaster","name":"Abcoaster","type":"Maschine","primary":["Bauch"],"secondary":[],"primaryDetails":["Bauchmuskeln"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"bayesian-curl","name":"Bayesian Curl","type":"Kabelzug","primary":["Bizeps"],"secondary":["Unterarme"],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"captains-chair-knee-raise","name":"Captain's Chair Knieheben","type":"Körpergewicht","primary":["Bauch"],"secondary":["Quadrizeps"],"primaryDetails":["Bauchmuskeln"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"hip-abduction","name":"Hüftabduktion","type":"Maschine","primary":["Gesäß"],"secondary":[],"primaryDetails":["Abduktoren"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"sled-leg-press","name":"Schlitten-Beinpresse","type":"Maschine","primary":["Quadrizeps","Gesäß"],"secondary":["Beinbeuger"],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"seated-db-lateral-raise","name":"Sitzendes Kurzhantel-Seitheben","type":"Kurzhantel","primary":["Schultern"],"secondary":[],"primaryDetails":["Mittlerer Deltamuskel"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"reverse-barbell-curl","name":"Umgekehrtes Langhantelcurl","type":"Langhantel","primary":["Unterarme"],"secondary":["Bizeps"],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"bent-over-row","name":"Vorgebeugtes Rudern","type":"Langhantel","primary":["Rücken"],"secondary":["Bizeps","Schultern"],"primaryDetails":["Oberer Rücken"],"secondaryDetails":["Latissimus","Hintere Schulter"],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"iso-lateral-shoulder-press","name":"Iso-laterales Schulterdrücken","type":"Maschine","primary":["Schultern"],"secondary":["Trizeps"],"primaryDetails":["Vorderer Deltamuskel"],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"incline-dumbbell-bench","name":"Schrägbankdrücken mit Kurzhanteln","type":"Kurzhantel","primary":["Brust"],"secondary":["Schultern","Trizeps"],"primaryDetails":["Obere Brust"],"secondaryDetails":["Vorderer Deltamuskel"],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"chest-supported-tbar-row","name":"Brustgestütztes T-Bar-Rudern","type":"Maschine","primary":["Rücken"],"secondary":["Bizeps","Schultern"],"primaryDetails":["Oberer Rücken"],"secondaryDetails":["Hintere Schulter","Latissimus"],"aliases":[],"activity":"Kraft","notes":"","settings":""},
{"id":"hammer-curl","name":"Hammer Curl","type":"Kurzhantel","primary":["Bizeps"],"secondary":["Unterarme"],"primaryDetails":[],"secondaryDetails":[],"aliases":[],"activity":"Kraft","notes":"","settings":""}
]
'''));

const regions = ['Alle','Oberkörper','Unterkörper','Rumpf','Ganzkörper','Weitere'];
const regionMuscles = <String,List<String>>{
 'Oberkörper':['Brust','Obere Brust','Mittlere Brust','Untere Brust','Schultern','Vorderer Deltamuskel','Mittlerer Deltamuskel','Hintere Schulter','Rücken','Trapezmuskeln','Oberer Rücken','Latissimus','Unterer Rücken','Bizeps','Trizeps','Unterarme'],
 'Unterkörper':['Quadrizeps','Beinbeuger','Gesäß','Abduktoren','Adduktoren','Waden'],
 'Rumpf':['Bauch','Bauchmuskeln','Schrägbauchmuskeln'],
 'Ganzkörper':['Ganzkörper'],
 'Weitere':['Cardio','Mobilität','Sport','Andere'],
};
String normalized(String s)=>s.toLowerCase().replaceAll('ä','ae').replaceAll('ö','oe').replaceAll('ü','ue').replaceAll('ß','ss').replaceAll(RegExp(r'[^a-z0-9]'),'');
List<String> names(Json e)=>[e['name'] as String,...strings(e['aliases']??[])];
bool sameExercise(Json a,Json b)=>a['type']==b['type']&&names(a).any((n)=>names(b).any((m)=>normalized(n)==normalized(m)));
String equipmentOf(Json e)=>e['equipmentDetail']??e['type'];
List<String> primaryLabels(Json e){
 final details=strings(e['primaryDetails']??[]);
 return [...details,...strings(e['primary']).where((m)=>!details.any((v)=>muscleDetailParents[v]==m))];
}
List<String> secondaryLabels(Json e){
 final details=strings(e['secondaryDetails']??[]);
 return [...details,...strings(e['secondary']).where((m)=>!details.any((v)=>muscleDetailParents[v]==m))];
}
// 0 = primary; 1 = secondary; 2 = broader anatomical category, not asserted activation.
int? muscleRank(Json e,String muscle){
 if(muscle=='Alle')return 0;
 if(activityKinds.contains(muscle))return (e['activity']??'Kraft')==muscle?0:null;
 final p=primaryLabels(e),s=secondaryLabels(e);
 if(p.contains(muscle)||strings(e['primary']).contains(muscle))return 0;
 if(s.contains(muscle)||strings(e['secondary']).contains(muscle))return 1;
 final parent=muscleDetailParents[muscle];
 if(parent!=null&&(strings(e['primary']).contains(parent)||strings(e['secondary']).contains(parent)))return 2;
 return null;
}
String exerciseRegion(Json e){
 if(['Cardio','Sport','Andere'].contains(e['activity']))return 'Weitere';
 final labels=primaryLabels(e);
 for(final region in regions.skip(1)){
 if(regionMuscles[region]!.any(labels.contains))return region;
 }
 return 'Weitere';
}
bool matchesRegion(Json e,String region)=>region=='Alle'||exerciseRegion(e)==region||regionMuscles[region]!.any((m)=>muscleRank(e,m)!=null);
List<Json> matchingExercises(List<Json> entries,{String query='',String region='Alle',String muscle='Alle',String equipment='Alle'}){
 final q=normalized(query);
 final xs=entries.where((e)=>e['archived']!=true&&names(e).any((n)=>normalized(n).contains(q))&&matchesRegion(e,region)&&muscleRank(e,muscle)!=null&&(equipment=='Alle'||equipmentOf(e)==equipment||e['type']==equipment)).toList();
 xs.sort((a,b){
 if(muscle!='Alle'){final r=muscleRank(a,muscle)!.compareTo(muscleRank(b,muscle)!);if(r!=0)return r;}
 else if(region=='Alle'){final r=regions.indexOf(exerciseRegion(a)).compareTo(regions.indexOf(exerciseRegion(b)));if(r!=0)return r;}
 return normalized(a['name']).compareTo(normalized(b['name']));
 });
 return xs;
}
String groupLabel(Json e,String region,String muscle)=>muscle!='Alle'?const ['Hauptmuskel','Unterstützende Muskulatur','Übergeordnete Zuordnung'][muscleRank(e,muscle)!]:region=='Alle'?exerciseRegion(e):region;

// Add only missing entries. Preserve renamed, archived and locally edited records.
int mergeStarterCatalog(Json snapshot){
 final es=rows(snapshot['exercises']);var added=0;
 for(final template in starterCatalog){
 final idMatch=findById(es,template['id']);
 if(idMatch!=null){
 if(sameExercise(idMatch,template)&&jsonEncode(idMatch['primary'])==jsonEncode(template['primary'])&&jsonEncode(idMatch['secondary'])==jsonEncode(template['secondary'])){
 for(final key in ['primaryDetails','secondaryDetails','aliases','equipmentDetail','activity']){
 if(template.containsKey(key))idMatch.putIfAbsent(key,()=>template[key]);
 }
 }
 continue;
 }
 if(es.any((e)=>sameExercise(e,template)))continue;
 if(es.length>=3000)break;
 es.add(clone(template));added++;
 }
 return added;
}

// This is an additive bundle, NOT the destructive full snapshot restore format.
Json validateCatalogBundle(dynamic raw){
 if(raw is! Json||raw['format']!='replog-catalog'||raw['version']!=1)throw const FormatException('Keine unterstützte RepLog-Übungs- und Plandatei.');
 validateSnapshot({'version':1,'exercises':raw['exercises'],'plans':raw['plans'],'workouts':[],'active':null});
 return raw;
}
void mergeCatalogBundle(Json snapshot,Json bundle){
 validateCatalogBundle(bundle);
 final es=rows(snapshot['exercises']),ps=rows(snapshot['plans']);
 final ids=<String,String>{};
 for(final e in rows(bundle['exercises'])){
 Json? match;
 for(final x in es){if(sameExercise(x,e)){match=x;break;}}
 if(match!=null){ids[e['id']]=match['id'];continue;}
 final next=clone(e);
 if(findById(es,next['id'])!=null)next['id']=uid();
 ids[e['id']]=next['id'];es.add(next);
 }
 for(final p in rows(bundle['plans'])){
 final next=clone(p);
 for(final i in rows(next['items'])){i['exerciseId']=ids[i['exerciseId']];}
 if(ps.any((x)=>(x['id']==next['id']||x['name']==next['name']||x['name']=='${next["name"]} (Import)')&&jsonEncode(x['items'])==jsonEncode(next['items'])))continue;
 if(findById(ps,next['id'])!=null)next['id']=uid();
 if(ps.any((x)=>x['name']==next['name']))next['name']='${next["name"]} (Import)';
 ps.add(next);
 }
}
