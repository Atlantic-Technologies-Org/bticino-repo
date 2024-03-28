/**
 * Created by mmarinelli on 30/10/2020.
 */

public with sharing class cloneHelper {
    /**
    * @Description:     Clone a list of SObject
    * @InputParameter:  Name of the SObject to clone
    *                   List of ids to be cloned
    **/
    public static List<SObject> methodClone(String objectString, List<Id> idToClone){
//** Recupero tutti i campi dell'SObject **//*
        Map<String, Schema.SObjectType> gd = Schema.getGlobalDescribe();
        Schema.SObjectType ctype = gd.get(objectString);
        Map<String, Schema.SObjectField> fmap = ctype.getDescribe().fields.getMap();
        List<String> apiNames = new List<String>();
        for(String apiName : fmap.keySet()){
            apiNames.add(apiName);
        }
        System.debug('cloneHelper::clone::apiNames: ' + apiNames);
//** Id trasformati in stringa per la query **//*
        List<String> objectIds = new List<String>();
        for (Id ix : idToClone) {
            objectIds.add('\'' + ix + '\'');
        }
        System.debug('cloneHelper::clone::objectIds: ' + objectIds);
//** Query dei sObject da clonare con tutti i campi **//*
        String query = 'SELECT ' + String.join(apiNames, ',') + ' FROM ' + objectString + ' WHERE Id IN (' + String.join(objectIds, ',') + ')';
        System.debug('cloneHelper::clone::query: ' + query);
//** Eseguo la query **//*
        List<SObject> sObjects = Database.query(query);
        System.debug('cloneHelper::clone::sObjects: ' + sObjects);
//** Clono gli sObjects **//*
        List<SObject> sObjectsCloned = new List<SObject>();
        for (SObject sobj : sObjects) {
            sObjectsCloned.add(sobj.clone());
        }
        System.debug('cloneHelper::clone::sObjectsCloned: ' + sObjectsCloned);
        //insert sObjectsCloned;
        for (SObject sobj : sObjectsCloned) {
            System.debug('cloneHelper::clone::sobj.Id: ' + sobj.Id);
        }
        return sObjectsCloned;
    }
}