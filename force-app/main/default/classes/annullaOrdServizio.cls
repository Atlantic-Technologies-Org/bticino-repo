/* Classe che gestisce l'annullamento di un Ordine di Servizio */
public class annullaOrdServizio {

    public String                odsID {get; set;}
    public Z_OrdineServizio__c   ods {get; set;}
    
    public annullaOrdServizio () {

        odsID = ApexPages.currentPage().getParameters().get('id');
        ods = [Select Z_TipoServizio__c, Z_Telefono_Intervento__c, Z_Telefono_Cliente__c, Z_Societa_Intervento__c, Z_Servizio__c,
               Z_Indirizzo_Intervento__c, Z_Localita_Intervento__c, Z_Data_Apertura_Intervento_Cat__c,
               Z_Serial_Number__c, Z_Provincia_Intervento__c, Z_Provincia_Cliente__c, Z_Prodotto_BT__c, Z_Posta_Elettronica_Intervento__c,
               Z_Posta_Elettronica_Cliente__c, Z_Materiale_Inviato__c, Z_Importo__c, Z_Fatturazione__c, Z_Difetto__c, Z_Contatto_Intervento__c,
               Z_Condizioni_di_Pagamento__c, Z_Cliente__c, Z_Cap_Intervento__c, Z_Cap_Cliente__c, Z_Articoli_da_Sostituire__c, Stato__c, Name, Id
               From Z_OrdineServizio__c
               Where Id = :odsID];    
    }
    
    public PageReference annulla() {  
        try{  
            ods.Stato__c = Cost.ODS_ANNULLATO;
            update ods;   
        } catch(Exception e)
        {
            SystemMessage.controllerError('annullaOrdServizio - Update', e);
        }
        
        Pagereference pageCS = new Pagereference('/' + odsID);
        return pageCS;
    }
    
}