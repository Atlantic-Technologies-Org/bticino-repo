/**
*	Autore:           Andrea Borsani
*	Data creazione:   11/06/2018
*	Descrizione:      Contiene variabili e metodi di utilità per le mappe
*
*	Classi di test:	Test_UtilMaps
*
*/
public class Util_Maps {
    
	public static void groupObjectBy2Keys(Map<Id, Map<Id, List<sObject>>> mapSObject, sObject sObj, Id keyLv1, Id keyLv2){
        
        if(!mapSObject.containsKey(keyLv1))
        
            //Grouping by 1st and 2nd level keys
            mapSObject.put(keyLv1, new Map<Id, List<SObject>>{
                                            keyLv2 =>
                                            new List<SObject>{sObj}
                                            }
                            );
        else{
            
            //Grouping by 2nd level key
            Map<Id, List<sObject>> tmpMapSObj =  mapSObject.get(keyLv1);
            groupObjectByKey(tmpMapSObj, sObj, keyLv2);
        }
    }

    public static void groupObjectByKey(Map<Id, List<sObject>> mapSObj, sObject sObj, Id key){
        
        if(!mapSObj.containsKey(key))
            mapSObj.put(key, new List<sObject>{sObj});
        else
            mapSObj.get(key).add(sObj);
    }
    
    //01/08/2022:ABorsani: added for BICSWT-1354 WEA - NUOVA DUE DILIGENCE
    public static void groupObjectBy2Keys(  Map<String, Map<String, List<SObject>>> mapSObject,
                                            SObject sObj, String keyLv1, String keyLv2) {
        
        //Grouping by 1st and 2nd level keys
        if (!mapSObject.containsKey(keyLv1)){
            
            mapSObject.put( keyLv1,
                    new Map<String, List<SObject>>{keyLv2 => new List<SObject>{sObj}}
            );
        } else {    //Grouping by 2nd level key
            
            Map<String, List<SObject>> tmpMapSObj = mapSObject.get(keyLv1);
            groupObjectByKey(tmpMapSObj, sObj, keyLv2);
        }
    }
    //
    
    public static void groupObjectByKey(Map<String, List<sObject>> mapSObj, sObject sObj, String key){
        
        if(!mapSObj.containsKey(key))
            mapSObj.put(key, new List<sObject>{sObj});
        else
            mapSObj.get(key).add(sObj);
    }
    
}