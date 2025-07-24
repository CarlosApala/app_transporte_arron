class Rutaresponse {
    Rutaresponse({
        required this.matchings,
        required this.tracepoints,
        required this.code,
        required this.uuid,
    });

    final List<Matching> matchings;
    final List<Tracepoint> tracepoints;
    final String? code;
    final String? uuid;

    factory Rutaresponse.fromJson(Map<String, dynamic> json){
        return Rutaresponse(
            matchings: json["matchings"] == null ? [] : List<Matching>.from(json["matchings"]!.map((x) => Matching.fromJson(x))),
            tracepoints: json["tracepoints"] == null ? [] : List<Tracepoint>.from(json["tracepoints"]!.map((x) => Tracepoint.fromJson(x))),
            code: json["code"],
            uuid: json["uuid"],
        );
    }

    Map<String, dynamic> toJson() => {
        "matchings": matchings.map((x) => x?.toJson()).toList(),
        "tracepoints": tracepoints.map((x) => x?.toJson()).toList(),
        "code": code,
        "uuid": uuid,
    };

}

class Matching {
    Matching({
        required this.confidence,
        required this.weightName,
        required this.weight,
        required this.duration,
        required this.distance,
        required this.legs,
        required this.geometry,
    });

    final double? confidence;
    final String? weightName;
    final double? weight;
    final double? duration;
    final double? distance;
    final List<Leg> legs;
    final Geometry? geometry;

    factory Matching.fromJson(Map<String, dynamic> json){
        return Matching(
            confidence: json["confidence"],
            weightName: json["weight_name"],
            weight: json["weight"],
            duration: json["duration"],
            distance: json["distance"],
            legs: json["legs"] == null ? [] : List<Leg>.from(json["legs"]!.map((x) => Leg.fromJson(x))),
            geometry: json["geometry"] == null ? null : Geometry.fromJson(json["geometry"]),
        );
    }

    Map<String, dynamic> toJson() => {
        "confidence": confidence,
        "weight_name": weightName,
        "weight": weight,
        "duration": duration,
        "distance": distance,
        "legs": legs.map((x) => x?.toJson()).toList(),
        "geometry": geometry?.toJson(),
    };

}

class Geometry {
    Geometry({
        required this.coordinates,
        required this.type,
    });

    final List<List<double>> coordinates;
    final String? type;

    factory Geometry.fromJson(Map<String, dynamic> json){
        return Geometry(
            coordinates: json["coordinates"] == null ? [] : List<List<double>>.from(json["coordinates"]!.map((x) => x == null ? [] : List<double>.from(x!.map((x) => x)))),
            type: json["type"],
        );
    }

    Map<String, dynamic> toJson() => {
        "coordinates": coordinates.map((x) => x.map((x) => x).toList()).toList(),
        "type": type,
    };

}

class Leg {
    Leg({
        required this.viaWaypoints,
        required this.admins,
        required this.weight,
        required this.duration,
        required this.steps,
        required this.distance,
        required this.summary,
    });

    final List<dynamic> viaWaypoints;
    final List<Admin> admins;
    final double? weight;
    final double? duration;
    final List<Step> steps;
    final double? distance;
    final String? summary;

    factory Leg.fromJson(Map<String, dynamic> json){
        return Leg(
            viaWaypoints: json["via_waypoints"] == null ? [] : List<dynamic>.from(json["via_waypoints"]!.map((x) => x)),
            admins: json["admins"] == null ? [] : List<Admin>.from(json["admins"]!.map((x) => Admin.fromJson(x))),
            weight: json["weight"],
            duration: json["duration"],
            steps: json["steps"] == null ? [] : List<Step>.from(json["steps"]!.map((x) => Step.fromJson(x))),
            distance: json["distance"],
            summary: json["summary"],
        );
    }

    Map<String, dynamic> toJson() => {
        "via_waypoints": viaWaypoints.map((x) => x).toList(),
        "admins": admins.map((x) => x?.toJson()).toList(),
        "weight": weight,
        "duration": duration,
        "steps": steps.map((x) => x?.toJson()).toList(),
        "distance": distance,
        "summary": summary,
    };

}

class Admin {
    Admin({
        required this.iso31661Alpha3,
        required this.iso31661,
    });

    final String? iso31661Alpha3;
    final String? iso31661;

    factory Admin.fromJson(Map<String, dynamic> json){
        return Admin(
            iso31661Alpha3: json["iso_3166_1_alpha3"],
            iso31661: json["iso_3166_1"],
        );
    }

    Map<String, dynamic> toJson() => {
        "iso_3166_1_alpha3": iso31661Alpha3,
        "iso_3166_1": iso31661,
    };

}

class Step {
    Step({
        required this.intersections,
        required this.maneuver,
        required this.name,
        required this.duration,
        required this.distance,
        required this.drivingSide,
        required this.weight,
        required this.mode,
        required this.geometry,
        required this.ref,
        required this.rotaryName,
    });

    final List<Intersection> intersections;
    final Maneuver? maneuver;
    final String? name;
    final double? duration;
    final double? distance;
    final String? drivingSide;
    final double? weight;
    final String? mode;
    final Geometry? geometry;
    final String? ref;
    final String? rotaryName;

    factory Step.fromJson(Map<String, dynamic> json){
        return Step(
            intersections: json["intersections"] == null ? [] : List<Intersection>.from(json["intersections"]!.map((x) => Intersection.fromJson(x))),
            maneuver: json["maneuver"] == null ? null : Maneuver.fromJson(json["maneuver"]),
            name: json["name"],
            duration: json["duration"],
            distance: json["distance"],
            drivingSide: json["driving_side"],
            weight: json["weight"],
            mode: json["mode"],
            geometry: json["geometry"] == null ? null : Geometry.fromJson(json["geometry"]),
            ref: json["ref"],
            rotaryName: json["rotary_name"],
        );
    }

    Map<String, dynamic> toJson() => {
        "intersections": intersections.map((x) => x?.toJson()).toList(),
        "maneuver": maneuver?.toJson(),
        "name": name,
        "duration": duration,
        "distance": distance,
        "driving_side": drivingSide,
        "weight": weight,
        "mode": mode,
        "geometry": geometry?.toJson(),
        "ref": ref,
        "rotary_name": rotaryName,
    };

}

class Intersection {
    Intersection({
        required this.bearings,
        required this.entry,
        required this.mapboxStreetsV8,
        required this.isUrban,
        required this.adminIndex,
        required this.out,
        required this.geometryIndex,
        required this.location,
        required this.intersectionIn,
        required this.turnWeight,
        required this.turnDuration,
        required this.duration,
        required this.weight,
        required this.trafficSignal,
        required this.railwayCrossing,
        required this.lanes,
        required this.classes,
    });

    final List<int> bearings;
    final List<bool> entry;
    final MapboxStreetsV8? mapboxStreetsV8;
    final bool? isUrban;
    final int? adminIndex;
    final int? out;
    final int? geometryIndex;
    final List<double> location;
    final int? intersectionIn;
    final double? turnWeight;
    final double? turnDuration;
    final double? duration;
    final double? weight;
    final bool? trafficSignal;
    final bool? railwayCrossing;
    final List<Lane> lanes;
    final List<String> classes;

    factory Intersection.fromJson(Map<String, dynamic> json){
        return Intersection(
            bearings: json["bearings"] == null ? [] : List<int>.from(json["bearings"]!.map((x) => x)),
            entry: json["entry"] == null ? [] : List<bool>.from(json["entry"]!.map((x) => x)),
            mapboxStreetsV8: json["mapbox_streets_v8"] == null ? null : MapboxStreetsV8.fromJson(json["mapbox_streets_v8"]),
            isUrban: json["is_urban"],
            adminIndex: json["admin_index"],
            out: json["out"],
            geometryIndex: json["geometry_index"],
            location: json["location"] == null ? [] : List<double>.from(json["location"]!.map((x) => x)),
            intersectionIn: json["in"],
            turnWeight: json["turn_weight"],
            turnDuration: json["turn_duration"],
            duration: json["duration"],
            weight: json["weight"],
            trafficSignal: json["traffic_signal"],
            railwayCrossing: json["railway_crossing"],
            lanes: json["lanes"] == null ? [] : List<Lane>.from(json["lanes"]!.map((x) => Lane.fromJson(x))),
            classes: json["classes"] == null ? [] : List<String>.from(json["classes"]!.map((x) => x)),
        );
    }

    Map<String, dynamic> toJson() => {
        "bearings": bearings.map((x) => x).toList(),
        "entry": entry.map((x) => x).toList(),
        "mapbox_streets_v8": mapboxStreetsV8?.toJson(),
        "is_urban": isUrban,
        "admin_index": adminIndex,
        "out": out,
        "geometry_index": geometryIndex,
        "location": location.map((x) => x).toList(),
        "in": intersectionIn,
        "turn_weight": turnWeight,
        "turn_duration": turnDuration,
        "duration": duration,
        "weight": weight,
        "traffic_signal": trafficSignal,
        "railway_crossing": railwayCrossing,
        "lanes": lanes.map((x) => x?.toJson()).toList(),
        "classes": classes.map((x) => x).toList(),
    };

}

class Lane {
    Lane({
        required this.indications,
        required this.valid,
        required this.active,
        required this.validIndication,
    });

    final List<String> indications;
    final bool? valid;
    final bool? active;
    final String? validIndication;

    factory Lane.fromJson(Map<String, dynamic> json){
        return Lane(
            indications: json["indications"] == null ? [] : List<String>.from(json["indications"]!.map((x) => x)),
            valid: json["valid"],
            active: json["active"],
            validIndication: json["valid_indication"],
        );
    }

    Map<String, dynamic> toJson() => {
        "indications": indications.map((x) => x).toList(),
        "valid": valid,
        "active": active,
        "valid_indication": validIndication,
    };

}

class MapboxStreetsV8 {
    MapboxStreetsV8({
        required this.mapboxStreetsV8Class,
    });

    final String? mapboxStreetsV8Class;

    factory MapboxStreetsV8.fromJson(Map<String, dynamic> json){
        return MapboxStreetsV8(
            mapboxStreetsV8Class: json["class"],
        );
    }

    Map<String, dynamic> toJson() => {
        "class": mapboxStreetsV8Class,
    };

}

class Maneuver {
    Maneuver({
        required this.type,
        required this.instruction,
        required this.bearingAfter,
        required this.bearingBefore,
        required this.location,
        required this.modifier,
        required this.exit,
    });

    final String? type;
    final String? instruction;
    final int? bearingAfter;
    final int? bearingBefore;
    final List<double> location;
    final String? modifier;
    final int? exit;

    factory Maneuver.fromJson(Map<String, dynamic> json){
        return Maneuver(
            type: json["type"],
            instruction: json["instruction"],
            bearingAfter: json["bearing_after"],
            bearingBefore: json["bearing_before"],
            location: json["location"] == null ? [] : List<double>.from(json["location"]!.map((x) => x)),
            modifier: json["modifier"],
            exit: json["exit"],
        );
    }

    Map<String, dynamic> toJson() => {
        "type": type,
        "instruction": instruction,
        "bearing_after": bearingAfter,
        "bearing_before": bearingBefore,
        "location": location.map((x) => x).toList(),
        "modifier": modifier,
        "exit": exit,
    };

}

class Tracepoint {
    Tracepoint({
        required this.matchingsIndex,
        required this.waypointIndex,
        required this.alternativesCount,
        required this.distance,
        required this.name,
        required this.location,
    });

    final int? matchingsIndex;
    final int? waypointIndex;
    final int? alternativesCount;
    final double? distance;
    final String? name;
    final List<double> location;

    factory Tracepoint.fromJson(Map<String, dynamic> json){
        return Tracepoint(
            matchingsIndex: json["matchings_index"],
            waypointIndex: json["waypoint_index"],
            alternativesCount: json["alternatives_count"],
            distance: json["distance"],
            name: json["name"],
            location: json["location"] == null ? [] : List<double>.from(json["location"]!.map((x) => x)),
        );
    }

    Map<String, dynamic> toJson() => {
        "matchings_index": matchingsIndex,
        "waypoint_index": waypointIndex,
        "alternatives_count": alternativesCount,
        "distance": distance,
        "name": name,
        "location": location.map((x) => x).toList(),
    };

}
