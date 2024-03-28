public class JSON2ApexBing {
	public static void consumeObject(JSONParser parser) {
		Integer depth = 0;
		do {
			JSONToken curr = parser.getCurrentToken();
			if (curr == JSONToken.START_OBJECT || 
				curr == JSONToken.START_ARRAY) {
				depth++;
			} else if (curr == JSONToken.END_OBJECT ||
				curr == JSONToken.END_ARRAY) {
				depth--;
			}
		} while (depth > 0 && parser.nextToken() != null);
	}

	public String authenticationResultCode {get;set;}
	public String brandLogoUri {get;set;}
	public String copyright {get;set;}
	public List<ResourceSets> resourceSets {get;set;}
	public Integer statusCode {get;set;}
	public String statusDescription {get;set;}
	public String traceId {get;set;}

	public JSON2ApexBing(JSONParser parser) {
		while (parser.nextToken() != JSONToken.END_OBJECT) {
			if (parser.getCurrentToken() == JSONToken.FIELD_NAME) {
				String text = parser.getText();
				if (parser.nextToken() != JSONToken.VALUE_NULL) {
					if (text == 'authenticationResultCode') {
						authenticationResultCode = parser.getText();
					} else if (text == 'brandLogoUri') {
						brandLogoUri = parser.getText();
					} else if (text == 'copyright') {
						copyright = parser.getText();
					} else if (text == 'resourceSets') {
						resourceSets = new List<ResourceSets>();
						while (parser.nextToken() != JSONToken.END_ARRAY) {
							resourceSets.add(new ResourceSets(parser));
						}
					} else if (text == 'statusCode') {
						statusCode = parser.getIntegerValue();
					} else if (text == 'statusDescription') {
						statusDescription = parser.getText();
					} else if (text == 'traceId') {
						traceId = parser.getText();
					} else {
						System.debug(LoggingLevel.WARN, 'Root consuming unrecognized property: '+text);
						consumeObject(parser);
					}
				}
			}
		}
	}
   
	
	public class ResourceSets {
		public Integer estimatedTotal {get;set;}
		public List<Resources> resources {get;set;}

		public ResourceSets(JSONParser parser) {
			while (parser.nextToken() != JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != JSONToken.VALUE_NULL) {
						if (text == 'estimatedTotal') {
							estimatedTotal = parser.getIntegerValue();
						} else if (text == 'resources') {
							resources = new List<Resources>();
							while (parser.nextToken() != JSONToken.END_ARRAY) {
								resources.add(new Resources(parser));
							}
						} else {
							System.debug(LoggingLevel.WARN, 'ResourceSets consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class Point {
		public String type {get;set;}
		public List<Double> coordinates {get;set;}

		public Point(JSONParser parser) {
			while (parser.nextToken() != JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != JSONToken.VALUE_NULL) {
						if (text == 'type') {
							type = parser.getText();
						} else if (text == 'coordinates') {
							coordinates = new List<Double>();
							while (parser.nextToken() != JSONToken.END_ARRAY) {
								coordinates.add(0);
							}
						} else {
							System.debug(LoggingLevel.WARN, 'Point consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class Resources {
		public String typem {get;set;}
		public List<Double> bbox {get;set;}
		public String name {get;set;}
		public Point point {get;set;}
		public Address address {get;set;}
		public String confidence {get;set;}
		public String entityType {get;set;}
		public List<GeocodePoints> geocodePoints {get;set;}
		public List<String> matchCodes {get;set;}

		public Resources(JSONParser parser) {
			while (parser.nextToken() != JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != JSONToken.VALUE_NULL) {
						if (text == '__type') {
							typem = parser.getText();
						} else if (text == 'bbox') {
							bbox = new List<Double>();
							while (parser.nextToken() != JSONToken.END_ARRAY) {
								bbox.add(0);
							}
						} else if (text == 'name') {
							name = parser.getText();
						} else if (text == 'point') {
							point = new Point(parser);
						} else if (text == 'address') {
							address = new Address(parser);
						} else if (text == 'confidence') {
							confidence = parser.getText();
						} else if (text == 'entityType') {
							entityType = parser.getText();
						} else if (text == 'geocodePoints') {
							geocodePoints = new List<GeocodePoints>();
							while (parser.nextToken() != JSONToken.END_ARRAY) {
								geocodePoints.add(new GeocodePoints(parser));
							}
						} else if (text == 'matchCodes') {
							matchCodes = new List<String>();
							while (parser.nextToken() != JSONToken.END_ARRAY) {
								matchCodes.add(String.valueOf(parser));
							}
						} else {
							System.debug(LoggingLevel.WARN, 'Resources consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class GeocodePoints {
		public String type {get;set;}
		public List<Double> coordinates {get;set;}
		public String calculationMethod {get;set;}
		public List<String> usageTypes {get;set;}

		public GeocodePoints(JSONParser parser) {
			while (parser.nextToken() != JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != JSONToken.VALUE_NULL) {
						if (text == 'type') {
							type = parser.getText();
						} else if (text == 'coordinates') {
							coordinates = new List<Double>();
							while (parser.nextToken() != JSONToken.END_ARRAY) {
								coordinates.add(0);
							}
						} else if (text == 'calculationMethod') {
							calculationMethod = parser.getText();
						} else if (text == 'usageTypes') {
							usageTypes = new List<String>();
							while (parser.nextToken() != JSONToken.END_ARRAY) {
								usageTypes.add(String.valueOf(parser));
							}
						} else {
							System.debug(LoggingLevel.WARN, 'GeocodePoints consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
   
   public class Address {
		public String addressLine {get;set;}
		public String adminDistrict {get;set;}
		public String adminDistrict2 {get;set;}
		public String countryRegion {get;set;}
		public String formattedAddress {get;set;}
		public String locality {get;set;}
		public String postalCode {get;set;}

		public Address(JSONParser parser) {
			while (parser.nextToken() != JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != JSONToken.VALUE_NULL) {
						if (text == 'addressLine') {
							addressLine = parser.getText();
						} else if (text == 'adminDistrict') {
							adminDistrict = parser.getText();
						} else if (text == 'adminDistrict2') {
							adminDistrict2 = parser.getText();
						} else if (text == 'countryRegion') {
							countryRegion = parser.getText();
						} else if (text == 'formattedAddress') {
							formattedAddress = parser.getText();
						} else if (text == 'locality') {
							locality = parser.getText();
						} else if (text == 'postalCode') {
							postalCode = parser.getText();
						} else {
							System.debug(LoggingLevel.WARN, 'Address consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}  
}