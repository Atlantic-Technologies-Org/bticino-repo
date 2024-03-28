/**
 * Created by Mattia on 19/02/2021.
 */

public with sharing class RicercaGerarchicaController {

    public class wrGerarchia{
        @AuraEnabled public String idProduct {get;set;}
        @AuraEnabled public String idMacroFamiglia {get;set;}
        @AuraEnabled public String nameProduct {get;set;}
        @AuraEnabled public String codeProduct {get;set;}
        @AuraEnabled public String recordTypeProduct {get;set;}
        @AuraEnabled public Boolean selectable {get;set;}
        @AuraEnabled public List<wrGerarchia> children {get;set;}
        public wrGerarchia(String idP, String nameP, String RTP,String codeP, String idMacroFam, Boolean selectable){
            idProduct = idP;
            idMacroFamiglia = idMacroFam;
            nameProduct = nameP;
            recordTypeProduct = RTP;
            codeProduct = codeP;
            this.selectable = selectable;
        }
    }

    @AuraEnabled
    public static List<wrGerarchia> getProductGerarchia (){

        Map<String, List<Product2>> mapProduct = new Map<String, List<Product2>>();
        Map<String, wrGerarchia> mapWrapper = new Map<String, wrGerarchia>();
        Map<String, wrGerarchia> mapWrapperSupporto = new Map<String, wrGerarchia>();
        String queryString = 'select  Id, Name, ProductCode, Z_Squadra__c,Z_Squadra__r.Name, Z_Squadra__r.ProductCode, Z_Macrofamiglia__c, ' +
                'Z_Macrofamiglia__r.Name, Z_Macrofamiglia__r.ProductCode, RecordType.Name,  ' +
                '(SELECT Id FROM PricebookEntries WHERE PriceBook2.Name = \'Standard Price Book\' ) ' +
                'from Product2 where isActive = true ' +
                ' AND AbilitatoAllaNegoziazione__c=true AND RecordType.Name !=\'Articolo\'';

        queryString+= ' ORDER BY ProductCode ASC ';
        List<Product2> listOfProd = Database.query(queryString);
        Map<Id,Product2> mapOfProduct = new Map<Id, Product2>(listOfProd);

        for (Product2 prod : listOfProd){
            if(prod.PricebookEntries.size()>0){
                if(prod.RecordType.Name.contains('Macrofamiglia')){
                    mapWrapper.put(prod.Id,new wrGerarchia(prod.Id, prod.Name, 'Macrofamiglia',prod.ProductCode,null, true) );
                }else if(prod.RecordType.Name.contains('Squadra')){
                    if(prod.Z_Macrofamiglia__c!=null){
                        mapWrapperSupporto.put(prod.Id,new wrGerarchia(prod.Id, prod.Name, 'Squadra',prod.ProductCode,prod.Z_Macrofamiglia__c,true) );
                    }
                } else {
                    List<Product2> listProduct = mapProduct.get(prod.RecordType.Name) != null ? mapProduct.get(prod.RecordType.Name) : new List<Product2>();
                    listProduct.add(prod);
                    mapProduct.put(prod.RecordType.Name,listProduct );
                }
            }
        }

        for(Product2 prod : mapProduct.get('Gruppo') ){
            wrGerarchia wrProd = mapWrapperSupporto.get(prod.Z_Squadra__c);
            if(wrProd!=null){
                if(wrProd.children == null){
                    wrProd.children = new List<wrGerarchia>();
                }
                wrProd.children.add(new wrGerarchia(prod.Id, prod.Name, 'Gruppo',prod.ProductCode, null,true) );
            }else{
                mapWrapperSupporto.put(prod.Z_Squadra__c,new wrGerarchia(prod.Z_Squadra__c, prod.Z_Squadra__r.Name, 'Squadra',prod.Z_Squadra__r.ProductCode, prod.Z_Macrofamiglia__c,false) );
                wrProd = mapWrapperSupporto.get(prod.Z_Squadra__c);
                wrProd.children = new List<wrGerarchia>();
                wrProd.children.add(new wrGerarchia(prod.Id, prod.Name, 'Gruppo',prod.ProductCode, null,true) );
            }
        }


        for(wrGerarchia prod : mapWrapperSupporto.values() ){
            wrGerarchia wrProd = mapWrapper.get(prod.idMacroFamiglia);
            if(wrProd!=null){
                if(wrProd.children == null){
                    wrProd.children = new List<wrGerarchia>();
                }
                wrProd.children.add(prod);
            }else{
                Product2 prodSupport = mapOfProduct.get(prod.idProduct);
                mapWrapper.put(prod.idMacroFamiglia,new wrGerarchia(prod.idMacroFamiglia, prodSupport.Z_Macrofamiglia__r.Name, 'Macrofamiglia',prodSupport.Z_Macrofamiglia__r.ProductCode, null,false) );
                wrProd = mapWrapper.get(prod.idMacroFamiglia);
                wrProd.children = new List<wrGerarchia>();
                wrProd.children.add(prod);
            }
        }



        return mapWrapper.values();
    }
}