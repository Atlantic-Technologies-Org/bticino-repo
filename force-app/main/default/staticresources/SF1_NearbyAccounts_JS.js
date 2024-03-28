$(document).ready(function () {
    bticino.fusion.nearbyAccounts.init();
});

var isSF1 = typeof sforce === 'undefined' ? false : true;
var longpress = false;
var mouseDown = false;
var startPress = new Date().getTime();;
var endPress = new Date().getTime();
var startTime = Date.now();

//var imgAssetRoot = "/resource/1528809946000/SF1_Commons/img/nearby_accounts/";
var imgAssetRoot = "/resource/1529663070000/SF1_Commons/img/nearby_accounts/";

var bticino = window.thisProject || {};
var update_timeout;
var directionsService = new google.maps.DirectionsService;
var directionsDisplay = new google.maps.DirectionsRenderer({
    suppressMarkers: true
});
bticino.fusion = window.thisProject.fusion || {};


var idRecord;
var projectCoords;

function retrieveIdRecord(){
    var url_string = window.location.href;
    var url = new URL(url_string);
    idRecord = url.searchParams.get("recordID");
    console.log('recupero idRecord ' + idRecord);

    if(idRecord=='' || idRecord==null || idRecord== undefined){
        document.getElementById("checkbox-1").checked = true;
        document.getElementById("checkbox-3").checked = true;

    }

    //return idRecord;
}

bticino.fusion.nearbyAccounts = {
    account: {},
    radius: 0,
    map: null,
    markerFactory: null,
    infoWindowFactory: null,
    currentGooglePlace: null, // Active string at google marker onclick
    currentAccountId: null,
    currentRecordType: null,
    myLocationMarker: null,
    markers: {
        "bticino": [],
        "google": [],
        "users": []
    },
    infowindow: null,
    placesService: null,
    imgAssetRoot: "/resource/1529663070000/SF1_Commons/img/nearby_accounts/",
    // imgAssetRoot: "/resource/1527772314000/SF1_Commons/img/nearby_accounts/",
    markerSize: 40,
    origin: {
        marker: null,
        latLng: null
    },
    destination: {
        marker: null,
        latLng: null
    },
    markerIcons: {
        CLUB: imgAssetRoot + "marker-generic.png",
        LOW_PRIORITY : imgAssetRoot + "ic_place_green_24px.png",
        MEDIUM_PRIORITY : imgAssetRoot + "ic_place_yellow_24px.png",
        HIGH_PRIORITY : imgAssetRoot + "ic_place_red_24px.png",
        /* LOW_PRIORITY: "7be600",
        MEDIUM_PRIORITY: "fdda00",
        HIGH_PRIORITY: "ff0027", */
        MY_LOCATION: imgAssetRoot + "ic_my_location_black_24px.png",
        //GOOGLE : imgAssetRoot + "marker-google.png",
        PLACES: imgAssetRoot + "ic_place_blue_24px.png",
        GOOGLE: "5ac4ff",
        GENERIC: imgAssetRoot + "marker-generic.png",
        SELECTED: imgAssetRoot + "marker-selected.png",
        bticino: imgAssetRoot + "marker-generic.png"
    },
    init: function () {
        //console.log('SF1_NearbyAccounts_JS - init Start');

        var app = bticino.fusion.nearbyAccounts;
        app.account = $("#account-data").val() != "" ? $.parseJSON($("#account-data").val()) : null;

        $(".radius-input").each(function () {
            $(this).slider({
                min: 0,
                max: 4,
                value: 0,
                tooltip: "hide"
            });
        });

        app.updateSliderUI();
        //return;
        app.loadMap(function () {
            //idRecord = retrieveIdRecord();
            console.log('cons log ' + idRecord);
            app.markerFactory = new app.MarkerFactory(app.map, app.markerIcons);
            app.infoWindowFactory = new app.InfoWindowFactory(app.map, app.placesService);
            app.loadSearchBox(app);
            //app.loadMainMarker();
            directionsDisplay.setMap(app.map);
            //app.searchbticinoAccount();



        });

        $(".navbar-collapse").css("max-height", ($(window).height() - 56) + "px");

        app.bindEvents(function () {

        });

        //app.loadCountryFields();

    },

    loadSearchBox : function(app) {
        console.log('search');
        var input = document.getElementById('pac-input');

        var options = {
            types : ['address']
        }
        app.map.controls[google.maps.ControlPosition.TOP_LEFT].push(input);
        srcBx = new google.maps.places.SearchBox(input, options);

        srcBx.addListener('places_changed', function(e) {
              var places = srcBx.getPlaces();
                if (places !== undefined && places.length > 0) {
                    var place = places[0];
                    app.map.setCenter(place.geometry.location);
                }


                var markerData = {
                    position: new google.maps.LatLng(app.map.getCenter().lat(), app.map.getCenter().lng()),
                    map: app.map,
                    title: "Posizione attuale",
                    draggable:true,
                    icon: app.markerIcons.MY_LOCATION

                };

                app.myLocationMarker.setMap(null);
                app.myLocationMarker = new google.maps.Marker(markerData);


                var geocoder = new google.maps.Geocoder;
                var infowindow = new google.maps.InfoWindow;

                //var dragged = false;



                google.maps.event.addListener(app.myLocationMarker, 'dragend', function(evt) {
                  console.log('drag');
                  //dragged = true;
                  var position = app.myLocationMarker.position;
                  app.map.setCenter(position);
                  app.myLocationMarker.setMap(app.map);
                  infowindow.close();
               });


                app.myLocationMarker.addListener('click', function() {
                  var position2 = app.myLocationMarker.position;
                  app.getAddressFromLatLang(geocoder,position2,app,infowindow);
                });

              //  app.myLocationMarker.setMap(app.map);
                console.log('qui 2! ');

        });
    },

    bindEvents: function (callback) {
        //console.log('SF1_NearbyAccounts_JS - bindEvents Start');

        $('.form-control.date.start').on('changeDate', function (e) {
            var startDate = $('.form-control.date.start').datepicker('getDate');
            $('.form-control.date.end').datepicker('setDate', startDate)
        });

        $(".radius-input").on("slide slideStop", function () {
            window.thisProject.fusion.nearbyAccounts.updateSliderUI($(this));
        });

        $(".search-object-btn").on("click", function (e) {
            directionsDisplay.setMap(null);
            e.preventDefault();
            bticino.ui.block();
            bticino.fusion.nearbyAccounts.searchbticinoAccount(function () {
                bticino.ui.unblock();
            });
            $(".navbar-collapse.in").collapse('hide');
            $(".navbar-toggle").addClass('collapsed');
        });

        /*$(".search-places-btn").on("click", function (e) {
            console.log('Click on Search Google Places');
            directionsDisplay.setMap(null);
            e.preventDefault();
            bticino.ui.block();
            bticino.fusion.nearbyAccounts.searchGooglePlaces(function () {
                bticino.ui.unblock();
            });
            $(".navbar-collapse.in").collapse('hide');
            $(".navbar-toggle").addClass('collapsed');
        });*/

        $(".search-users-btn").on("click", function (e) {
            directionsDisplay.setMap(null);
            e.preventDefault();
            bticino.ui.block();
            bticino.fusion.nearbyAccounts.searchUsers(function () {
                bticino.ui.unblock();
            }, {});
            $(".navbar-collapse.in").collapse('hide');
            $(".navbar-toggle").addClass('collapsed');
        });

        $(".search-account-users-btn").on("click", function (e) {
            directionsDisplay.setMap(null);
            e.preventDefault();
            bticino.ui.block();
            bticino.fusion.nearbyAccounts.searchUsers(function () {
                bticino.fusion.nearbyAccounts.searchAccountByName(function () {
                    bticino.ui.unblock();
                });
            }, {});
            $(".navbar-collapse.in").collapse('hide');
            $(".navbar-toggle").addClass('collapsed');
        });

        $('.categories-container input[type="checkbox"]').change(function (e) {
            var checked = $(this).prop("checked"),
                container = $(this).parent(),
                siblings = container.siblings();

            var checked = $(this).is(":checked");

            $(this).parent().siblings("ul").children("li").each(function () {
                $(this).children("label").children("input[type='checkbox']").prop("checked", checked);
            });
        });

        $(window).on("orientationchange resize", function (event) {
            $(".navbar-collapse").css("max-height", ($(window).height() - 56) + "px");
        });
        /*
        $(document).on('click', '.app-link-checkin', function (e) {
            var app = bticino.fusion.nearbyAccounts;
            $('#account-id').val($(this).attr('data-account-id'));
            app.openVisit({
                id: $(this).attr('data-account-id'),
                name: $(this).attr('data-account-name'),
                recordType: $(this).attr('recordType')
            });
        });
        */
        /*
        $(document).on('click', '.btn-confirm-checkin', function (e) {
            var $modal = $('#modal-checkin');
            $modal.find('.modal-body').slideUp();
            $modal.find('.modal-footer').slideUp();
            $modal.find('.modal-loader').slideDown();

            var app = bticino.fusion.nearbyAccounts;
            var accountId = $('#account-id').val();

            var recordType = bticino.fusion.nearbyAccounts.currentRecordType;
            var visitData = app.getVisitFormData();
            SF1NearbyAccounts.createAccountEvent(accountId, JSON.stringify(visitData), recordType, function (result, event) {
                if (event.status) {
                    if (result) {
                        $modal.modal('hide');
                    } else {
                        $modal.find('.modal-body').slideDown();
                        $modal.find('.modal-footer').slideDown();
                        $modal.find('.modal-loader').slideUp();
                        warningAlert("Warning", "You have to fill at least one marketing attribute.");
                    }
                } else {
                    $modal.find('.modal-body').slideDown();
                    $modal.find('.modal-footer').slideDown();
                    $modal.find('.modal-loader').slideUp();
                    errorAlert("Error", event.message);
                    //errorAlert("Error", "An error occured during the event creation. Please, try again.");
                }
            }, {
                escape: true
            });
        });*/

        $(document).on('click', 'span.sfdc-link', function (e) {
            sforce.one.navigateToSObject($(this).attr('data-id'));
        });

        $(".erase-btn").on("click", function (e) {
            e.preventDefault();
            directionsDisplay.setMap(null);
            var dataMarkers = $(this).attr("data-markers").split(" ");

            //MVitamia Resolve Bug
            for (var h = 0; h < dataMarkers.length; h++) {
                for (var i = 0; i < bticino.fusion.nearbyAccounts.markers[dataMarkers[h]].length; i++) {
                    bticino.fusion.nearbyAccounts.markers[dataMarkers[h]][i].setMap(null);
                }
            }
        });

        if (callback !== undefined) {
            callback();
        }
    },
    updateSliderUI: function (element) {
        //console.log('SF1_NearbyAccounts_JS - updateSliderUI Start');
        var values = [1, 5, 10, 25, 50];
        var app = bticino.fusion.nearbyAccounts;
        if (element === undefined) {
            element = $(".radius-input");
        }
        var r = element.slider('getValue');
        r = values[r];
        $(".radius-label").text(r);
        app.radius = r;
    },

    loadProjectCoords : function() {

    console.log('idRecord ' + idRecord)
    if(idRecord!='' && idRecord!=null && idRecord!=undefined){
        SF1NearbyAccounts.getInitProject(idRecord,function (result, event) {

                console.log('getInitProject result ' + JSON.stringify(result));
                console.log('getInitProject event ' + JSON.stringify(event));
                projectCoords = result;

            });
        }


    },

    setLatLang: function (lat, long, position, pos) {
        var app = bticino.fusion.nearbyAccounts;
        var isProjectPage = true;
        if(lat==null || lat == '' || lat == undefined || long==null || long == '' || long == undefined){
            isProjectPage = false;
            lat = position.coords.latitude;
            long = position.coords.longitude;
        } else {
            position = pos;
        }

        app.map.setCenter(new google.maps.LatLng(lat, long));

        var markerData = {
            position: new google.maps.LatLng(lat, long),
            map: app.map,
            title: "Posizione attuale",
            draggable:true,
            icon: app.markerIcons.MY_LOCATION
        };

        app.myLocationMarker = new google.maps.Marker(markerData);
        console.log('qui 1!');

        var geocoder = new google.maps.Geocoder;
        var infowindow = new google.maps.InfoWindow;
        //var dragged = false;

        google.maps.event.addListener(bticino.fusion.nearbyAccounts.myLocationMarker, 'dblclick', function (event) {
            event = JSON.parse(JSON.stringify(event));
            selectMarker(bticino.fusion.nearbyAccounts.myLocationMarker, event);
        });

        google.maps.event.addListener(app.myLocationMarker, 'dragend', function(evt) {
        console.log('drag');
          //dragged = true;
          position = app.myLocationMarker.position;
          app.map.setCenter(position);
          app.myLocationMarker.setMap(app.map);
          infowindow.close();

        });


        app.myLocationMarker.addListener('click', function() {

          app.getAddressFromLatLang(geocoder,position,app,infowindow);


        });

        console.log('isProjectPage ' +isProjectPage);
        if(isProjectPage){
            app.searchbticinoAccount();
        }


    },


    loadMap: function (callback) {
        //console.log('SF1_NearbyAccounts_JS - loadMap Start');
        var app = bticino.fusion.nearbyAccounts;
        var $map = $("#map-canvas");
        var mapOptions = {
            center: new google.maps.LatLng($map.attr("data-lat"), $map.attr("data-lon")),
            zoom: 15
        };
        var loadDefaultMap = function () {
            var app = bticino.fusion.nearbyAccounts;

            mapOptions.center = new google.maps.LatLng(45.7817977,12.0608873,17);
            // Cesena
            mapOptions.zoom = 2;

            app.map = new google.maps.Map(document.getElementById("map-canvas"), mapOptions);

            //app.placesService = new google.maps.places.PlacesService(app.map);
            if (callback !== undefined) {
                callback();
            }
        };

        function selectMarker(marker, event) {
            if (marker.getAnimation() == google.maps.Animation.BOUNCE) {
                marker.setAnimation(null);
                bticino.fusion.nearbyAccounts.origin.marker = null;
                bticino.fusion.nearbyAccounts.origin.latLng = null;
            } else {
                if (bticino.fusion.nearbyAccounts.origin.latLng == null) {
                    marker.setAnimation(google.maps.Animation.BOUNCE);
                    bticino.fusion.nearbyAccounts.origin.marker = marker;
                    bticino.fusion.nearbyAccounts.origin.latLng = new google.maps.LatLng(event.latLng.lat, event.latLng.lng);
                } else {
                    bticino.fusion.nearbyAccounts.destination.marker = marker;
                    bticino.fusion.nearbyAccounts.destination.latLng = new google.maps.LatLng(event.latLng.lat, event.latLng.lng);
                    marker.setAnimation(google.maps.Animation.BOUNCE);
                    bticino.fusion.nearbyAccounts.getRoute();
                }
            }
        }

        // Given Latitude and Longintude






        if (($map.attr("data-lat") !== undefined && $map.attr("data-lon") !== undefined)) {
            app.map = new google.maps.Map(document.getElementById("map-canvas"), mapOptions);
            //app.placesService = new google.maps.places.PlacesService(app.map);




            google.maps.event.addListener(bticino.fusion.nearbyAccounts.myLocationMarker, 'dblclick', function (event) {
                event = JSON.parse(JSON.stringify(event));
                selectMarker(bticino.fusion.nearbyAccounts.myLocationMarker, event);
            });


            if (callback !== undefined) {
                callback();
            }
        }
        // Undefined Latitude and Longintude, but geolocation capability
        else if (Modernizr.geolocation) {
			var navigationObject = {};
            navigationObject.appCodeName__c = navigator.appCodeName;
            navigationObject.appName__c = navigator.appName;
            navigationObject.appVersion__c = navigator.appVersion;
            navigationObject.cookieEnabled__c = navigator.cookieEnabled;
            //navigationObject.geolocation__c = navigator.geolocation;
            navigationObject.language__c =  navigator.language;
            navigationObject.onLine__c = navigator.onLine;
            navigationObject.platform__c =  navigator.platform;
            navigationObject.product__c = navigator.product;
            navigationObject.userAgent__c = navigator.userAgent;
            SF1NearbyAccounts.saveMapInfo(navigationObject, null, function (result, event) {
                console.log('saveMapInfo result ' + JSON.stringify(result));
                if (callback !== undefined) {
                    callback();
                }
            });

            navigator.geolocation.getCurrentPosition(
                // Success
                function (position) {

                    //console.log('lat ' + position.coords.latitude + ' long  ' + position.coords.longitude);
                    navigationObject.Latitudine__c =  position.coords.latitude;
                    navigationObject.Longitudine__c = position.coords.longitude;
                    var elapsedTime = Date.now() - startTime;
					var formattedMillisecond = (elapsedTime / 1000).toFixed(3);
					SF1NearbyAccounts.saveMapInfo(navigationObject, formattedMillisecond, function (result, event) {
						console.log('saveMapInfo result ' + JSON.stringify(result));
						if (callback !== undefined) {
							callback();
						}
					});


                    var app = bticino.fusion.nearbyAccounts;
                    mapOptions.center = new google.maps.LatLng(position.coords.latitude, position.coords.longitude);
                    mapOptions.zoom = 15;

                    app.map = new google.maps.Map(document.getElementById("map-canvas"), mapOptions);
                    //app.placesService = new google.maps.places.PlacesService(app.map);

                    //app.placesService = new google.maps.places.PlacesService(app.map);

                    //alert(position.coords.latitude+' '+position.coords.longitude);
                    retrieveIdRecord();
                    console.log('idRecord ' + idRecord)
                    if(idRecord!='' && idRecord!=null && idRecord!=undefined){
                        SF1NearbyAccounts.getInitProject(idRecord,function (result, event) {
                            var pos= google.maps.LatLng(result.lat, result.long);
                            console.log('getInitProject result ' + JSON.stringify(result));
                            console.log('getInitProject event ' + JSON.stringify(event));
                            app.setLatLang(result.lat, result.long, position, pos);
                            if (callback !== undefined) {
                                callback();
                            }
                        });
                    } else {
                        app.setLatLang(null,null,position, null);
                        if (callback !== undefined) {
                            callback();
                        }

                    }



                },
                // Error
                function () {
                    loadDefaultMap();
                }, {});
        }
        // Undefined Latitude and Longintude, but geolocation capability
        else {
            loadDefaultMap();
        }
    },

    getAddressFromLatLang: function (geocoder,position,app,infowindow) {


    var latString = app.map.getCenter().lat();
    var longString = app.map.getCenter().lng();



    var  latlng = {lat: latString , lng: longString};


    geocoder.geocode({'location': latlng}, function(results, status) {
       if (status === 'OK') {
         if (results[0]) {
         var arrayList = results[0].address_components;
         var indirizzo;
         var numero;
         var cap;
         var citta;
         var provincia;
         var stato;
         for(var ind in arrayList){
            var addressElement = arrayList[ind];
            console.log('mappa ' + JSON.stringify(addressElement));
            if(addressElement!=undefined && addressElement.types!=undefined && addressElement.types.length>0){
              console.log(addressElement.types[0]);
              if(addressElement.types[0]=='route')
                indirizzo = addressElement.short_name;
              if(addressElement.types[0]=='street_number')
                numero = addressElement.short_name;
              if(addressElement.types[0]=='postal_code')
                cap = addressElement.short_name;
              if(addressElement.types[0]=='administrative_area_level_3')
                citta = addressElement.short_name;
              if(addressElement.types[0]=='administrative_area_level_2'){

                provincia = addressElement.short_name;
              }

              if(addressElement.types[0]=='country'){
                console.log('shotrt name ' + addressElement.long_name);
                  stato = addressElement.short_name;
              }

              }
        }

        indirizzo = indirizzo+' '+numero;

        //TODO spostare in trigger
        var lavoroObject = "{'CreatoDaMappa__c':true,'Z_Latitudine__c':'"+latString+"','Z_Longitudine__c':'"+longString+"','Z_CAP__c':'"+cap+"','Z_Indirizzo__c':'"+indirizzo+"','Z_Provincia__c':'"+provincia+"','Z_citta__c':'"+citta+"','Z_Nazione__c':'"+stato+"'}";

        var opportunityObject = "{'Z_Latitudine__c':'"+latString+"','Z_Longitudine__c':'"+longString+"','Cantiere_CAP__c':'"+cap+"','Cantiere_via__c':'"+indirizzo+"','Cantiere_provincia__c':'"+provincia+"','Cantiere_citta__c':'"+citta+"','Cantiere_Nazione__c':'"+stato+"'}";

        var eventObject = "{'CreatoDaMappa__c':true,'Z_Latitudine__c':'"+latString+"','Z_Longitudine__c':'"+longString+"','Z_CAP__c':'"+cap+"','Z_Via__c':'"+indirizzo+"','Z_CliProvincia__c':'"+provincia+"','Z_Localit__c':'"+citta+"','Z_nazione__c':'"+stato+"'}";

           var myContent = '<div style="text-align:center"><div style="margin-bottom:5px">'+(results[0].formatted_address).toUpperCase()+'</div>';
           myContent += '<div style="float:left; width:33%"><a class="app-link app-link-checkin"  onClick="sforce.one.createRecord(\'Z_Progetto__c\', null ,'+lavoroObject+' );"><img src="/img/icon/bridge32.png" style="margin-bottom:3px"/><br/>Crea Progetto</a></div>';

           myContent += '<div style="float:left;width:34%"><a class="app-link app-link-checkin"  onClick="sforce.one.createRecord(\'Opportunity\', null ,'+opportunityObject+' );"><img src="/img/icon/hands32.png" style="margin-bottom:3px"/><br/>Crea Opportunità</a></div>';
           myContent += '<div style="float:left;width:33%"><a class="app-link app-link-checkin"  onClick="sforce.one.createRecord(\'Event\', null ,'+eventObject+' );" ><img src="/img/icon/home32.png" style="margin-bottom:3px"/><br/>Crea Visita</a></div><div style="clear:both"></div></div>';

           infowindow.setContent(myContent);
           infowindow.open(app.map, app.myLocationMarker);

        } else {
           window.alert('No results found');
         }
       } else {
         window.alert('Geocoder failed due to: ' + status);
       }
     });

   },


    /*loadCountryFields : function() {
        SF1NearbyAccounts.getCountryAttributes(function(result, event) {
            var select = $('select.countries[name="Country__c"]');
            if (select.length > 0) {
                select.html('');
                var valuesArray = [];
                for (var j in result.values) {
                    valuesArray.push([j, result.values[j]])
                }

                for (var k in valuesArray) {
                    if (valuesArray[k][0] != undefined) {
                        var defaultValue = ((result.properties.default && valuesArray[k][0] == result.properties.default) ? "selected='selected'" : "");
                        select.append($("<option value='" + valuesArray[k][0] + "' " + defaultValue + ">" + valuesArray[k][1] + "</option>"));
                    }
                }

            }
        });
    },

    loadMainMarker: function () {
        //console.log('SF1_NearbyAccounts_JS - loadMainMarker ');

        var app = bticino.fusion.nearbyAccounts;
        var accountId = $('#account-id').val();

        if (accountId != null && accountId != '') {
            SF1NearbyAccounts.getAccount(accountId, function (result, event) {
                //console.log('SF1_NearbyAccounts_JS - loadMainMarker result ');
				console.log(result);
                if (result != null && result.Lat__c && result.Lon__c) {

                    app.GoogleMapObject = {
                        'id': result.Id,
                        'name': result.Name,
                        'phone': result.Phone,
                        'address': (result.BillingStreet || '') + ', ' + (result.BillingPostalCode || '') + ' ' + (result.BillingCity || '') + ' ' + (result.BillingState || '') + ', ' + (result.BillingCountry || '') + ' ',
                        'lat': result.Lat__c,
                        'lon': result.Lon__c,
                        'lob': result.LOB__c
                    };

                    app.map.setCenter(new google.maps.LatLng(app.GoogleMapObject.lat, app.GoogleMapObject.lon));
                    var m = app.markerFactory.fromAccount(app.GoogleMapObject, {
                        icon: {
                            url: app.markerIcons.SELECTED,
                            origin: new google.maps.Point(0, 0),
                            anchor: new google.maps.Point(Math.round(app.markerSize / 2), app.markerSize),
                            scaledSize: new google.maps.Size(app.markerSize, app.markerSize)
                        }
                    });
                    app.infoWindowFactory.fromAccount(m, app.GoogleMapObject);
                } else if (!(result.Lat__c && result.Lon__c)) {
                    errorAlert("Error", "The Account fields longitude and latitude are missing.");
                } else {
                    errorAlert("Error", event.message);
                }
            });
        }
    },*/

    loadNearbies: function (result) {
        //console.log('SF1_NearbyAccounts_JS - loadNearbies Start');
        var app = bticino.fusion.nearbyAccounts;
        for (var i = 0; i < result.length; i++) {
            var gmo = result[i];
            var marker = app.markerFactory.fromAccount(gmo);
            app.infoWindowFactory.fromAccount(marker, gmo);
            app.markers.bticino.push(marker);
        }



            var zoom;

            switch (app.radius)
              {
                  case 1:
                      zoom = 15;
                      break;
                  case 5:
                      zoom = 13;
                      break;
                  case 10:
                      zoom = 12;
                      break;
                  case 25:
                      zoom = 10;
                      break;
                  case 50:
                      zoom = 9;
                      break;
                  default:
                      zoom = 12;
              };


            app.map.setZoom(zoom);

        bticino.ui.unblock();
    },
    searchbticinoAccount: function (callback) {
        console.log('SF1_NearbyAccounts_JS - searchbticinoAccount Start');
        //var radiusText = $("#radiusText").val();

        var areUsersRecords = $('input[id="checkbox-mine"]').is(":checked");
        var criteriaSearch = $("#criteriaSearch").val();
        var selectedMacrocat =  $("select[id$='selectedMacrocat']").val();
        var selectedMercato =  $("select[id$='selectedMercato']").val();
        console.log('myFilters ' + criteriaSearch + ' ' + areUsersRecords + ' ' + selectedMacrocat);

        var filterList = [];
        filterList.push(criteriaSearch);
        filterList.push(areUsersRecords);
        filterList.push(selectedMacrocat);
        filterList.push(selectedMercato);

        var app = bticino.fusion.nearbyAccounts;
        // Clearing previous markers
        var tgmarks = app.markers.bticino;
        for (var i = 0; i < tgmarks.length; i++) {
            app.markers.bticino[i].setMap(null);
        }
        app.markers.bticino = [];
        if (app.infowindow) {
            app.infowindow.close();
        }

        var objTypeList = [];

        var $checboxes = $(".categories-container input[type='checkbox']");
        if ($checboxes.length === 0) {
            $checboxes = $(".filters-container.hidden-xs .categories-container input[type='checkbox']");
        }

        $checboxes.each(function () {
          var $this = $(this);
          if ($this.is(":checked") && $this.attr("ap-objType") != null) {
            objTypeList = objTypeList.concat($this.attr("ap-objType").split(","));
          }
        });

        //var objectType = $('input[name="objectType"]:checked').val();

        var center = app.map.getCenter();
        //alert(center.lat()+' '+center.lng());
        console.log('searchbticinoAccount objTypeList ' + objTypeList)
        if(objTypeList.length>0)
            SF1NearbyAccounts.getNearbyEntities(center.lat(), center.lng(), app.radius, objTypeList, filterList, function (result, event) {
                console.log('SF1_NearbyAccounts_JS - searchbticinoAccount  parameters ' + center.lat() + ' ' + center.lng() + ' ' +app.radius)
               //console.log('SF1_NearbyAccounts_JS - searchbticinoAccount result' +result.length + ' ' + JSON.stringify(result));
                if (event.status) {
                    var googleMapsObjectList = [];
                    for (var i = 0; i < result.length; i++) {
                        var gmo = new app.GoogleMapObject();
                        var r = result[i];
                        gmo.name = r.Name;
                        gmo.id = r.Id;
                        //gmo.email = r.MainEmail__c;
                        //a.phone = r.Phone;
                        gmo.street = r.BillingStreet;
                        gmo.cap = r.BillingPostalCode;
                        gmo.city = r.BillingCity ;
                        gmo.state = r.BillingState;
                        gmo.nazione = r.BillingCountry;
                        gmo.address = (r.BillingStreet || '') + ', ' + (r.BillingPostalCode || '') + ' ' + (r.BillingCity || '') + ' ' + (r.BillingState || '') + ', ' + (r.BillingCountry || '') + ' ';
                        gmo.lat = r.BillingLatitude;
                        gmo.lon = r.BillingLongitude;
                        //a.website = r.Website;
                        gmo.TypeOfObject = r.TypeOfObject;
                        googleMapsObjectList.push(gmo);
                    }
                    app.loadNearbies(googleMapsObjectList);
                    if (callback !== undefined) {
                        callback();
                    }
                } else if (event.type === 'exception') {
                    errorAlert("Error", event.message);
                } else {
                    errorAlert("Error", event.message);
                }
            }, {
                escape: true
            });

    },
    searchAccountByName: function (callback) {
        //console.log('SF1_NearbyAccounts_JS - searchAccountByName Start');
        //var selectField = $('select.countries[name="Country__c"]');
        var textField = $('input.account-name[name="Name"]');
        //var country = selectField.val();
        var name = textField.val();
        if (name) {
            var app = bticino.fusion.nearbyAccounts;
            // Clearing previous markers
            var tgmarks = app.markers.bticino;
            for (var i = 0; i < tgmarks.length; i++) {
                app.markers.bticino[i].setMap(null);
            }
            app.markers.bticino = [];
            if (app.infowindow) {
                app.infowindow.close();
            }

            //alert("Country: " + country + ", name: " + name);

            SF1NearbyAccounts.getAccountsByInfo(name /*, country*/ , function (result, event) {
                if (event.status) {
                    var accounts = [];
                    for (var i = 0; i < result.length; i++) {
                        var a = new app.Account();
                        var r = result[i];
                        a.name = r.Name;
                        a.id = r.Id;
                        a.email = r.MainEmail__c;
                        a.phone = r.Phone;
                        a.address = (r.BillingStreet || '') + ', ' + (r.BillingPostalCode || '') + ' ' + (r.BillingCity || '') + ' ' + (r.BillingState || '') + ', ' + (r.BillingCountry || '') + ' ';
                        a.lat = r.Lat__c;
                        a.lon = r.Lon__c;
                        a.lob = r.LOB__c;
                        accounts.push(a);
                    }
                    app.loadNearbies(accounts);
                    if (callback !== undefined) {
                        callback();
                    }
                } else if (event.type === 'exception') {
                    //exception case code
                } else {}
            }, {
                escape: true
            })
        } else {
            warningAlert("Warning", "You have to insert the account name you are looking for.");
            if (callback !== undefined) {
                callback();
            }
        }
    },
    searchUsers: function (callback, options) {
        //console.log('SF1_NearbyAccounts_JS - searchUsers Start');
        for (var i = 0; i < bticino.fusion.nearbyAccounts.markers.users.length; i++) {
            bticino.fusion.nearbyAccounts.markers.users[i].setMap(null);
        }
        bticino.fusion.nearbyAccounts.markers.users = [];
        var app = bticino.fusion.nearbyAccounts;
        var center = app.map.getCenter();
        SF1NearbyAccounts.getUsers(center.lat(), center.lng(), app.radius, function (results, event) {
            if (event.status) {
                for (var i = 0; i < results.length; i++) {
                    var m = app.markerFactory.fromUser(results[i], options);
                    app.markers.users.push(m);
                    app.infoWindowFactory.fromUser(m, results[i]);
                }
                if (callback !== undefined) {
                    callback();
                }
            } else if (event.type === 'exception') {
                //exception case code
            } else {}
        }, {
            escape: true
        });
    },
    searchGooglePlaces : function(callback) {
        var app = bticino.fusion.nearbyAccounts;
        var center = app.map.getCenter();
        var radius = app.radius * 750;
        var placeTypes = [];

        $(".categories-container input[type='radio']:visible").each(function() {
            var $this = $(this);
            if ($this.is(":checked") && $this.attr("data-google-category") != null) {
                placeTypes = placeTypes.concat($this.attr("data-google-category").split(","));
            }
            console.log(placeTypes);
        });

        if (placeTypes.length === 0) {
            if (callback !== undefined) {
                callback();
            }
            return;
        }

        var request = {
            location : center,
            radius : radius,
            types : placeTypes
        };

        console.log(request);
        for (var i = 0; i < app.markers.google.length; i++) {
            app.markers.google[i].setMap(null);
        }
        app.markers.google = [];


			//var pinImage = new google.maps.MarkerImage("http://chart.apis.google.com/chart?chst=d_map_pin_letter&chld=%E2%80%A2|" + app.markerIcons.GOOGLE,
			var pinImage = new google.maps.MarkerImage( this.markerIcons.PLACES,
                new google.maps.Size(34, 34),
				new google.maps.Point(0,0),
				new google.maps.Point(10, 34));

        var markerOptions = {
            title : "Click for more details",
			icon : pinImage
            /*icon : {
                url : app.markerIcons.GOOGLE,
                origin : new google.maps.Point(0, 0),
                anchor : new google.maps.Point(Math.round(app.markerSize / 2), app.markerSize),
                scaledSize : new google.maps.Size(app.markerSize, app.markerSize)
            }*/
        };

        /*app.placesService.radarSearch(request, function(results, status) {
            if (status === google.maps.places.PlacesServiceStatus.OK || status === google.maps.places.PlacesServiceStatus.ZERO_RESULTS) {
                console.log(results.length);
                console.log(results);
                for (var i = 0; i < results.length; i++) {
                    //console.log(results[i]);
                    var m = app.markerFactory.fromRadarSearch(results[i], markerOptions);

                    app.markers.google.push(m);
                    app.infoWindowFactory.fromRadarSearch(m, results[i]);
                }
                if (callback !== undefined) {
                    callback();
                }
            }
        });*/
    },
    /*
    openVisit: function (account) {
        console.log('SF1_NearbyAccounts_JS - OpenVisit Start');
        var now = new Date();
        var someMinsAgo = new Date(now.getTime() - (60 * 60 * 1000));
        // 60 mins ago
        var $modal = $('#modal-checkin');

        $modal.find('.modal-body').css('display', '');
        $modal.find('.modal-footer').css('display', '');
        $modal.find('.modal-loader').css('display', 'none');
        bticino.fusion.nearbyAccounts.currentRecordType = account.recordType;

        SF1NearbyAccounts.getContacts(account.id, account.recordType, function (result, event) {
            for (var i in result) {
                var vo = result[i];
                var selected = $('select.visit-detail[name="' + i + '"]');
                if (selected.length > 0) {
                    selected.html('');
                    var sortable = [];
                    for (var j in vo.values) {
                        sortable.push([j, vo.values[j]])
                    }



                    selected.append($("<option value=''> -- </option>"));

                    for (var k in sortable) {
                        if (sortable[k][0]) {
                            var defaultValue = (vo.properties.default && sortable[k][0].includes(vo.properties.default)) ? "selected='selected'" : "";
                            selected.append($("<option value='" + sortable[k][0] + "' " + defaultValue + ">" + sortable[k][1] + "</option>"));
                        }
                    }
                }
            }
        });

        SF1NearbyAccounts.getMarketingAttributes(account.id, function(result, event) {

            var $container = $('.marketing-attributes');
            $container.html('');
            for (i in result) {
                var ma = result[i];
                var elem = null;
                if (ma.properties.type === 'picklist') {
                    elem = '<div class="form-group"><label>' + ma.properties.label + '</label><select class="form-control" name="' + i + '">';
                    var selected = '';
                    elem += '<option value=""> -- </option>';
                    for (var j in ma.values) {
                        selected = (ma.properties.default !== undefined && ma.properties.default == j) ? 'selected="selected"' : '';
                        elem += '<option value="' + j + '" ' + selected + '>' + ma.values[j] + '</option>';
                    }
                    elem += '</select></div>';
                } else if (ma.properties.type === 'multipicklist') {
                    //elem = '<label>' + ma.properties.label + '</label><div class="multiselect-options">';
                    elem = '<div class="form-group"><a data-toggle="collapse" href="#multiselect-options-' + i + '" aria-expanded="false" aria-controls="multiselect-options-' + i + '"><label><i class="fa fa-check-square-o"></i> ' + ma.properties.label + '</label></a></div>';
                    elem += '<div class="multiselect-options collapse" id="multiselect-options-' + i + '">';
                    var defaults = ma.properties.default === undefined ? [] : ma.properties.default.split(';');
                    for (var j in ma.values) {
                        var isDefault = $.inArray(j, defaults) > -1 ? true : false;
                        elem += '<div class="btn-group" data-toggle="buttons"><label class="btn btn-default ' + ( isDefault ? "active" : "" ) + '"><input name="' + i + '[' + j + ']" type="checkbox" autocomplete="off" ' + ( isDefault ? "checked" : "" ) + '>' + ma.values[j] + '</label></div>';
                    }
                    elem += '</div>';
                } else if (ma.properties.type === 'boolean') {
                    elem = '<div class="form-group"><input type="checkbox" sftype="boolean" name="' + i + '" ' + ((ma.properties.default == "true") ? 'checked' : '') + '/><label> ' + ma.properties.label + '</label></div>';
                } else if (ma.properties.type === 'string') {
                    elem = '<div class="form-group"><label>' + ma.properties.label + '</label><br/><input class="form-control input-string" type="text" value="' + ((ma.properties.default) ? ma.properties.default : '') + '" sftype="string" name="' + i + '" /></div>';
                }
                $container.append(elem);
            }
        });

        $modal.find('.modal-title').text(account.name);
        $('[name="accountId"]').val(account.id);

        $('.form-control.date').datepicker({
            startView: 1,
            todayBtn: "linked",
            autoclose: true,
            todayHighlight: true,
            format: "dd M yyyy"
        }).datepicker('update', new Date());

        SF1NearbyAccounts.getEventTimeAndDescription(account.id, account.recordType, function (result, event) {
            $('input.subject[name="Subject"]').val(result.Subject);
            $('textarea.description[name="Description"]').val(result.Description);
            var startDateTime = new Date(result.StartDateTime);
            var endDateTime = new Date(result.EndDateTime);

            $('.clockpicker-start').clockpicker({
                placement: "top",
                align: "right",
                donetext: "<i class='fa fa-check'></i>",
                autoclose: true
            }).val(("0" + startDateTime.getHours()).slice(-2) + ":" + ("0" + startDateTime.getMinutes()).slice(-2));

            $('.clockpicker-end').clockpicker({
                placement: "top",
                align: "right",
                donetext: "<i class='fa fa-check'></i>",
                autoclose: true
            }).val(('0' + endDateTime.getHours()).slice(-2) + ":" + ('0' + endDateTime.getMinutes()).slice(-2));
        });
        $modal.modal();
    },*/
    getVisitFormData: function () {
        //console.log('SF1_NearbyAccounts_JS - getVisitFormData Start');
        var $modal = $('.modal-body-checkin');
        var data = {};

        // INPUT, SELECT
        $modal.find('input[type=text]:not(.date),select,textarea').each(function () {
            var $input = $(this);
            if ($input.val() != '') {
                data[$input.attr('name')] = $input.val();
            }
        });

        // MULTI-SELECT AND SINGLE CHECKBOX
        $modal.find('input[type=checkbox]').each(function () {
            var $input = $(this);
            if ($input.attr('sftype') != "boolean") {
                var checks = [];
                var name = $input.attr('name').match(/^(.*)\[/)[1];
                if ($input.is(':checked')) {
                    var val = $input.attr('name').match(/\[(.*)\]/)[1];
                    if (data[name] == undefined) {
                        data[name] = [];
                    }
                    data[name].push(val);
                }
            } else {
                data[$input.attr('name')] = $input.is(':checked');
            }
        });

        var startDateTime = $('.form-control.date.start').datepicker('getDate');
        var startTime = $('.form-control.clockpicker-start').val();
        startDateTime.setHours(startTime.substring(0, 2), startTime.substring(3, 5));
        data['StartDateTime'] = startDateTime.toISOString();

        var endDateTime = $('.form-control.date.start').datepicker('getDate');
        var endTime = $('.form-control.clockpicker-end').val();
        endDateTime.setHours(endTime.substring(0, 2), endTime.substring(3, 5));
        data['EndDateTime'] = endDateTime.toISOString();

        return data;
    },

    /*
     * MarkerFactory class
     */
    MarkerFactory: function (map, markerIcons) {
        //console.log('SF1_NearbyAccounts_JS - MarkerFactory Start');

        this.map = map;
        this.markerIcons = markerIcons;

        /** Builds a marker from a bticino account object
         *
         * @param {type} account
         * @param {type} options
         * @returns {google.maps.Marker}
         */
        this.fromAccount = function (gmo, options) {
          console.log('mydeb ' + JSON.stringify(gmo));
            var icon = null;
            var app = bticino.fusion.nearbyAccounts;


            switch (gmo.TypeOfObject) {

                case "Account":
                    icon = this.markerIcons.LOW_PRIORITY;
                    break;

                case "Lavoro":
                    icon = this.markerIcons.MEDIUM_PRIORITY;
                    break;

                case "Opportunity":
                    icon = this.markerIcons.HIGH_PRIORITY;
                    break;
                default:
                    icon = this.markerIcons.GENERIC;
            }

            var pinImage = icon;



            var markerData = {
                position: new google.maps.LatLng(gmo.lat, gmo.lon),
                map: this.map,
                title: gmo.name,
                animation: google.maps.Animation.DROP,
                icon: pinImage
            };

            for (var i in options) {
                if (markerData[i] !== undefined) {
                    markerData[i] = options[i];
                }
            }
            return new google.maps.Marker(markerData);
        };

        this.fromUser = function (user, options) {
            //console.log('SF1_NearbyAccounts_JS - MarkerFactory this.fromUser Start');
            var app = bticino.fusion.nearbyAccounts;
            var icon = this.markerIcons.bticino;

            var markerData = {
                position: new google.maps.LatLng(user.Latitude__c, user.Longitude__c),
                map: this.map,
                title: user.Name,
                animation: google.maps.Animation.DROP,
                icon: {
                    url: icon,
                    origin: new google.maps.Point(0, 0),
                    anchor: new google.maps.Point(Math.round(app.markerSize / 2), app.markerSize),
                    scaledSize: new google.maps.Size(app.markerSize, app.markerSize)
                }
            };
            for (var i in options) {
                if (markerData[i] !== undefined) {
                    markerData[i] = options[i];
                }
            }
            return new google.maps.Marker(markerData);
        }, this.fromRadarSearch = function (result, options) {
            //console.log('SF1_NearbyAccounts_JS - MarkerFactory this.fromRadarSearch Start');

            var markerData = {
                position: result.geometry.location,
                map: this.map,
                title: ""
            };

            for (var i in options) {
                markerData[i] = options[i];
            }

            return new google.maps.Marker(markerData);
        };
    },

    /*
     * InfoWindowFactory class
     */
    InfoWindowFactory: function (map, placesService) {
        //console.log('SF1_NearbyAccounts_JS - InfoWindowFactory Start');
        this.map = map;
        this.placesService = placesService;

        function selectMarker(marker, event) {
            if (marker.getAnimation() == google.maps.Animation.BOUNCE) {
                marker.setAnimation(null);
                bticino.fusion.nearbyAccounts.origin.marker = null;
                bticino.fusion.nearbyAccounts.origin.latLng = null;
            } else {
                if (bticino.fusion.nearbyAccounts.origin.latLng == null) {
                    marker.setAnimation(google.maps.Animation.BOUNCE);
                    bticino.fusion.nearbyAccounts.origin.marker = marker;
                    bticino.fusion.nearbyAccounts.origin.latLng = new google.maps.LatLng(event.latLng.lat, event.latLng.lng);
                } else {
                    bticino.fusion.nearbyAccounts.destination.marker = marker;
                    bticino.fusion.nearbyAccounts.destination.latLng = new google.maps.LatLng(event.latLng.lat, event.latLng.lng);
                    marker.setAnimation(google.maps.Animation.BOUNCE);
                    bticino.fusion.nearbyAccounts.getRoute();
                }
            }
        }

        function addMarkerEvents(marker) {
            //console.log('SF1_NearbyAccounts_JS - InfoWindowFactory addMarkerEvents Start');
            google.maps.event.addListener(marker, 'dblclick', function (event) {
                update_timeout = 1;
                event = JSON.parse(JSON.stringify(event));
                selectMarker(marker, event);
            });




            /*google.maps.event.addListener(marker, 'mousedown', function(event){
				mouseDown = true;
                startPress = new Date().getTime();
				if(isSF1)
					setTimeout(function(){
						if(mouseDown){
							update_timeout = 1;
							event = JSON.parse(JSON.stringify(event));
							selectMarker(marker, event);
						}
					},500);
            });

			google.maps.event.addListener(marker, 'mousemove', function(event){
				mouseDown = false;
            });

			google.maps.event.addListener(marker, 'mouseup', function(event){
				if(mouseDown){
					mouseDown = false;
					endPress = new Date().getTime();
						longpress = (endPress - startPress < 500) ? false : true;
				}
			});*/
        }

        this.fromAccount = function (marker, gmo) {
            //console.log('SF1_NearbyAccounts_JS - InfoWindowFactory this.fromAccount Start ' +  JSON.stringify(gmo));
            var getInfowindow = function (gmo) {

                //var websiteLink = (account.Website) ? "<a target='_blank' href='" + account.Website + "'>" : "";
                var websiteLink = '';
                var windowContent = "<div class='info-window'>";
                windowContent += websiteLink + "<h4 class='name'>" + gmo.name + "</h4> <p class=''>" + gmo.address + "</p>";
                bticino.fusion.nearbyAccounts.currentAccountId = gmo.id;



                windowContent += "<span onclick=\'bticino.fusion.nearbyAccounts.openAccount()\'><a class='sfdc-link' target=\'_top\'><img src='/img/icon/perAccounts32.png' /><br/><span>View</span></a></span>";

                if (gmo.phone != null) {
                    windowContent += "<a class='app-link' target='_top' href='tel:" + String(account.phone).replace(/ /g, '') + "'><i class='fa fa-phone'></i><span>Call</span></a>";
                }

                if (gmo.email != null) {
                    windowContent += "<a class='app-link' target='_top' href='mailto:" + account.email + "'><i class='fa fa-envelope'></i><span>Email</span></a>";
                }


                console.log('GMO ' + JSON.stringify(gmo));

                var eventObject = "{'CreatoDaMappa__c':true,'WhatId':'"+gmo.id+"','Z_Latitudine__c':'"+gmo.lat+"','Z_Longitudine__c':'"+gmo.lon+"','Z_CAP__c':'"+gmo.cap+"','Z_Via__c':'"+gmo.address+"','Z_CliProvincia__c':'"+gmo.state+"','Z_Localit__c':'"+gmo.city+"','Z_nazione__c':'"+gmo.nazione+"'}";

                windowContent += '<div class="app-link app-link-checkin"  onClick="sforce.one.createRecord(\'Event\', null  ,'+eventObject+');" recordType="' + gmo.recordType + '" data-account-id="' + gmo.id + '" data-account-name="' + gmo.name + '" ><img src="/img/icon/home32.png" style="margin-bottom:3px"/><br/><span>Check In</span></div> ';

                windowContent += "</div>";
                return new google.maps.InfoWindow({
                    content: windowContent,
                    position: new google.maps.LatLng(gmo.Lat__c, gmo.Lon__c),
                    maxWidth: 200
                });
            };

            //marker.info = getInfowindow(account);

            addMarkerEvents(marker);

            google.maps.event.addListener(marker, 'click', function (event) {
                update_timeout = 0;
                if (!longpress || !isSF1)
                    setTimeout(function () {
                        if (update_timeout == 0) {
                            if (marker.getAnimation() !== null) {
                                marker.setAnimation(null);
                            }
                            var info = getInfowindow(gmo);
                            var iw = bticino.fusion.nearbyAccounts.infowindow;
                            if (iw) {
                                iw.close();
                            }
                            info.open(map, marker);
                            bticino.fusion.nearbyAccounts.infowindow = info;
                        }
                    }, 300);
            });
        };

        this.fromUser = function (marker, user) {
            //console.log('SF1_NearbyAccounts_JS - InfoWindowFactory this.fromUser Start');
            marker.userData = user;
            var getInfowindow = function (user) {

                var windowContent = "<div class='info-window'>";
                windowContent += "<h4 class='name'>" + user.Name + "</h4>";
                windowContent += "<br /><span><i class='fa fa-clock-o'></i> " + new Date(user.PositionLastDate__c).toLocaleTimeString() + "</span><br />";
                windowContent += "<div class='user-calendar' data-userid='" + user.Id + "'><br /><br /><i class='fa fa-circle-o-notch fa-spin'></i></div>";
                windowContent += "</div>";
                return new google.maps.InfoWindow({
                    content: windowContent,
                    position: new google.maps.LatLng(user.lat, user.lon),
                    maxWidth: 200
                });
            };

            marker.info = getInfowindow(user);


            addMarkerEvents(marker);

            google.maps.event.addListener(marker, 'click', function () {
                update_timeout = 0;
                if (!longpress || !isSF1)
                    setTimeout(function () {
                        if (update_timeout == 0) {
                            if (marker.getAnimation() !== null) {
                                marker.setAnimation(null);
                            }
                            var iw = bticino.fusion.nearbyAccounts.infowindow;
                            if (iw) {
                                iw.close();
                            }
                            marker.info.open(map, marker);
                            bticino.fusion.nearbyAccounts.infowindow = marker.info;
                            // Fetching user agenda on-demand
                            $('.user-calendar:visible').html('<i class="fa fa-circle-o-notch fa-spin"></i>');
                            SF1NearbyAccounts.getUserEvents(marker.userData.Id, //new Date().toISOString(), new Date().toISOString(),
                                function (result, event) {
                                    if (result.length == 0) {
                                        $('.user-calendar:visible').html('<br />No events found.');
                                    } else {
                                        var view = '<ul>';
                                        for (var i = 0; i < result.length; i++) {
                                            var e = result[i];
                                            var startDate = new Date(e.StartDateTime);
                                            var endDate = new Date(e.EndDateTime);

                                            view += '<li>' + '<div class="event-date">' + startDate.toLocaleTimeString() + '</div>' + '<a target="_blank" href="/' + e.Id + '"><div class="event-location">' + (e.Account != null ? (e.Account.BillingCity + ' (' + e.Account.BillingState + ')') : (e.AccountAddress__c || e.Subject)) + '</div></a>' + '</li>';
                                        }
                                        view += '</ul>';
                                        $('.user-calendar:visible').html(view);
                                    }
                                });
                        }
                    }, 300);
            });
        }, this.fromRadarSearch = function (marker, result) {
            //console.log('SF1_NearbyAccounts_JS - InfoWindowFactory this.fromRadarSearch Start');
            marker.searchResult = result;
            marker.placesService = this.placesService;


            addMarkerEvents(marker);

            google.maps.event.addListener(marker, 'click', function () {
                update_timeout = 0;
                if (!longpress || !isSF1)
                    setTimeout(function () {
                        if (update_timeout == 0) {
                            if (marker.getAnimation() !== null) {
                                marker.setAnimation(null);
                            }
                            /*marker.placesService.getDetails(marker.searchResult, function (placeResult, placesServiceStatus) {
                                if (placesServiceStatus === google.maps.places.PlacesServiceStatus.OK) {
                                    var info = getInfowindow(placeResult);
                                    var iw = bticino.fusion.nearbyAccounts.infowindow;
                                    if (iw) {
                                        iw.close();
                                    }
                                    info.open(map, marker);
                                    bticino.fusion.nearbyAccounts.infowindow = info;
                                }
                            });*/
                        }
                    }, 300);
            });

            var getInfowindow = function (place) {
                bticino.fusion.nearbyAccounts.currentGooglePlace = place;
                var windowContent = "<div class='info-window'>";
                var websiteLink = (place.website) ? "<a target='_blank' href='" + place.website + "'>" : "";
                windowContent += websiteLink + "<h4 class='name'>";
                if (place.icon !== undefined) {
                    windowContent += "<img src='" + place.icon + "' class='place-icon'/> ";
                }
                windowContent += place.name + "</h4>" + ((place.website) ? "</a>" : "") + "<p class=''>" + place.formatted_address + "</p>";

                if (place.international_phone_number != null) {
                    windowContent += "<a class='app-link' target='_top' href='tel:" + String(place.international_phone_number).replace(/ /g, '') + "'><i class='fa fa-phone'></i><span>Call</span></a>";
                }
                //windowContent += '<span onclick=\'bticino.fusion.nearbyAccounts.createLead()\'><a class=\'app-link\' target=\'_top\'><i class=\'fa fa-cloud-upload\'></i><span>Add</span></a></span>';

                //if (place.formatted_address != null) {
                //    windowContent += '<a class="app-link" target="_blank" href="https://maps.google.com/?daddr=' + encodeURIComponent(place.formatted_address) + '"><i class="fa fa-location-arrow"> </i><span>Nav</span></a> ';
                //}

                //windowContent += '<div class="app-link"><i class="fa fa-cloud-upload"></i><span>Add to Salesforce</span></div>';

                windowContent += "</div>";
                return new google.maps.InfoWindow({
                    content: windowContent,
                    position: place.geometry.location,
                    maxWidth: 200
                });
            };
        };
    },
    openAccount: function (e) {
        //console.log('SF1_NearbyAccounts_JS - openAccount Start');
        var accountId = bticino.fusion.nearbyAccounts.currentAccountId;
        if (accountId) {
            if (isSF1) {
                sforce.one.navigateToSObject(accountId);
                //sforce.one.editRecord(result); //Doesn't work. Case opened: Collision Detection Issue on SF1 (14699925).
            } else {
                window.open('/' + accountId, '_blank');
            }
        }
    },
    /*
    createLead: function (e) {
        //console.log('SF1_NearbyAccounts_JS - createLead Start');
        var place = bticino.fusion.nearbyAccounts.currentGooglePlace;
        var lead = {
            "Phone": validatePhoneNumber(place.international_phone_number), //validation rule
            "LastName": (place.name.length > 35) ? place.name.substring(0, 35) : place.name, //validation rule
            "Company": place.name,
            "Website": place.website,
            "Country": getAddressComponent(place, "country"),
            "Street": getAddressComponent(place, "route") + " " + getAddressComponent(place, "street_number"),
            "PostalCode": getAddressComponent(place, "postal_code"),
            "State": getAddressComponent(place, "administrative_area_level_2"),
            "City": getAddressComponent(place, "locality"),
            "MLOB__c": getMLob(place.types),
            "Latitude": place.geometry.location.lat(),
            "Longitude": place.geometry.location.lng()
        };

        function validatePhoneNumber(phone) {
            if (phone) {
                phone = (phone.length > 15) ? phone.substring(0, 15) : phone;
                phone = phone.replace(/ /g, "");
                phone = phone.replace(/-/g, "");
                phone = phone.replace(/\//g, "");
            }
            return phone;
        }
        bticino.ui.block();
        SF1NearbyAccounts.createLead(
            JSON.stringify(lead),
            function (result, event) {
                bticino.ui.unblock();
                if (event.status) {
                    if (isSF1) {

                        sforce.one.navigateToSObject(result);
                        //sforce.one.editRecord(result); //Doesn't work. Case opened: Collision Detection Issue on SF1 (14699925).
                    } else {
                        window.open('/' + result + '/e', '_blank');
                        //window.location.href = '/' + result + '/e';
                    }
                } else {
                    errorAlert("Error", event.message);
                }
            }
        );

        function getAddressComponent(place, comp) {
            for (var i = 0; i < place.address_components.length; i++)
                if (comp == place.address_components[i].types[0])
                    return place.address_components[i].short_name;
            return null;
        }

        function getMLob(types) {
            for (var i = 0; i < types.length; i++) {
                switch (types[i]) {
                    case "gym":
                        return "CLUB";
                    case "lodging":
                    case "spa":
                        return "HOSPITALITY";
                    case "school":
                    case "university":
                    case "health":
                    case "hospital":
                    case "physiotherapist":
                        return "HCP";
                    case "general_contractors":
                        return "OTHER";
                }
            }
            return null;
        }
    },*/
    getRoute: function () {
        //console.log('SF1_NearbyAccounts_JS - getRoute Start');

        /******** GOOGLE DIRECTIONS *******/
        directionsDisplay.setMap(null);
        directionsDisplay.setMap(bticino.fusion.nearbyAccounts.map);
        directionsService.route({
            origin: bticino.fusion.nearbyAccounts.origin.latLng,
            destination: bticino.fusion.nearbyAccounts.destination.latLng,
            travelMode: google.maps.TravelMode.DRIVING
        }, function (response, status) {
            if (status === google.maps.DirectionsStatus.OK) {
                directionsDisplay.setDirections(response);
                infoAlert('Info', response.routes[0].legs[0].duration.text + ' (' + response.routes[0].legs[0].distance.text + ')');
            } else {
                errorAlert('Error', 'Directions request failed due to ' + status);
            }
            bticino.fusion.nearbyAccounts.origin.marker.setAnimation(null);
            bticino.fusion.nearbyAccounts.destination.marker.setAnimation(null);
            bticino.fusion.nearbyAccounts.origin.marker = null;
            bticino.fusion.nearbyAccounts.destination.marker = null;
            bticino.fusion.nearbyAccounts.origin.latLng = null;
            bticino.fusion.nearbyAccounts.destination.latLng = null;
        });


    },

    /*
     * Account class
     */
    Account: function () {
        this.id = null;
        this.name = null;
        this.email = null;
        this.address = null;
        this.phone = null;
        this.lat = null;
        this.lon = null;

        this.website = null;
        this.recordType = null;
    },

    /*
     * GoogleMapObject class
     */
    GoogleMapObject: function () {
        this.id = null;
        this.name = null;
        this.email = null;
        this.street = null;
        this.cap = null;
        this.city = null;
        this.state = null;
        this.address = null;
        this.nazione = null;
        this.phone = null;
        this.lat = null;
        this.lon = null;
        this.TypeOfObject = null;
        this.website = null;
        this.recordType = null;

    }

};