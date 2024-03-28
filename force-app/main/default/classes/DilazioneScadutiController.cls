/**
 * Created by lsenesi on 2/25/2019.
 */

public with sharing class DilazioneScadutiController {

    public static final String CLASS_NAME = DilazioneScadutiController.class.getName();
    public static VFC_DilazionePagamento_New dilPagamento = new VFC_DilazionePagamento_New();
    public static List<WrapperCodice> listCodici = new List<WrapperCodice>();

    @AuraEnabled
    public static List<WrapperCodice> listCodici(String accId){
        List<Z_Codice_Cliente_Bic_Esic__c> listCodiciEsic = retrieveListCodiceEsic(accId);
        if(!listCodiciEsic.isEmpty()){
            for(Z_Codice_Cliente_Bic_Esic__c codice : listCodiciEsic){
                Boolean isObsoleto = codice.Z_Flag_Obsoleto_Esic__c;
                if(!isObsoleto){
                    VFC_DilazionePagamento_New.WRP_GetDilazioniPagamentoResult result = dilPagamento.getCreditDetailDataFromErp(codice);
                    if (result.scaduto30gg!=null && result.scaduto30x60gg!=null && result.scaduto60x90gg!=null && result.scadutoOver90gg!=null) {
                        Decimal scaduto = result.scaduto30gg + result.scaduto30x60gg + result.scaduto60x90gg + result.scadutoOver90gg;
                        WrapperCodice wrapper = new WrapperCodice(codice.Z_Codice_Cliente_Esic__c, scaduto,
                                result.scaduto30gg, result.scaduto30x60gg, result.scaduto60x90gg, result.scadutoOver90gg);
                        listCodici.add(wrapper);
                    }
                }
            }
        }
        System.debug('### ' + CLASS_NAME + ' - LISTCODICI: ' + listCodici);
        return listCodici;
    }

    @AuraEnabled
    public static Boolean isMacrocategoriaAvailable(String accId){
    	
        Account acc = [	SELECT	Id, Name, Z_Macrocategoria__c
        				FROM	Account
        				WHERE	Id = :accId];
        				
        return acc.Z_Macrocategoria__c!='GG' && acc.Z_Macrocategoria__c!='EC' && acc.Z_Macrocategoria__c!='GD';
    }

    @AuraEnabled
    public static List<Z_Codice_Cliente_Bic_Esic__c> retrieveListCodiceEsic(String accId){
    	
        return [SELECT	Id, Name, Z_Codice_Cliente_Esic__c, Z_Flag_Obsoleto_Esic__c
        		FROM	Z_Codice_Cliente_Bic_Esic__c
        		WHERE	Id_Account__c = :accId and
        				Z_Flag_Obsoleto_Esic__c=false];
        		
    }

    public class WrapperCodice{

        @AuraEnabled public String codice { get; set; }
        @AuraEnabled public String scaduto { get; set; }
        @AuraEnabled public String scaduto30gg { get; set; }
        @AuraEnabled public String scaduto30x60gg { get; set; }
        @AuraEnabled public String scaduto60x90gg { get; set; }
        @AuraEnabled public String scadutoOver90gg { get; set; }

        public WrapperCodice(String codice, Decimal scaduto, Decimal scaduto30gg, Decimal scaduto30x60gg, Decimal scaduto60x90gg, Decimal scadutoOver90gg){
            this.codice = codice;
            this.scaduto = String.valueOf(scaduto);
            this.scaduto30gg = String.valueOf(scaduto30gg);
            this.scaduto30x60gg = String.valueOf(scaduto30x60gg);
            this.scaduto60x90gg = String.valueOf(scaduto60x90gg);
            this.scadutoOver90gg = String.valueOf(scadutoOver90gg);
        }
    }

}