/**
 * Class to manage Web Service Configurazione Portali
 *
 * @lasUpdate 1/03/2017
 * @author Gianluca Tessitore
 *
 */

global class WS_IAM_ConfigurazionePortali {

    webservice static Response ConfigurazionePortali() {
        System.debug('WS_IAM_ConfigurazionePortali.ConfigurazionePortali(): start');

        Response webServiceResponse   = new Response(); 
        List<Z_Portale__c> portalList = new List<Z_Portale__c>();

        try {
            portalList  = [SELECT Z_PortaleMasterForm__c, Z_Codice__c, Z_URL__c, Z_Dominio__c, Z_DescrPortale__c, Z_AnagraficaCompleta__c FROM Z_Portale__c WHERE Z_Attivo__c = true];

            for (Z_Portale__c portal : portalList) {

                Portali portalResponse = new Portali();

                if (String.isNotBlank(portal.Z_PortaleMasterForm__c))                       portalResponse.iam_id                   = portal.Z_PortaleMasterForm__c;
                if (String.isNotBlank(portal.Z_Codice__c))                                  portalResponse.codice_portale_web       = portal.Z_Codice__c;
                if (String.isNotBlank(portal.Z_URL__c))                                     portalResponse.url_portale_web          = portal.Z_URL__c;
                if (String.isNotBlank(portal.Z_Dominio__c))                                 portalResponse.dominio_portale_web      = portal.Z_Dominio__c;
                if (String.isNotBlank(portal.Z_DescrPortale__c))                            portalResponse.descrizione_portale_web  = portal.Z_DescrPortale__c;
                if (!UtilsSObject.isObjectBlank(portal))                                    portalResponse.z_flagAnagraficaCompleta = portal.Z_AnagraficaCompleta__c;

                webServiceResponse.portalList.add(portalResponse);
            }

            webServiceResponse.error = new Error('0', 'Codice Valido');

        } catch (Exception e) {
           
           webServiceResponse.error = new Error('-1', 'Errore generico: ' + e.getMessage());
        }

        System.debug('WS_IAM_ConfigurazionePortali.ConfigurazionePortali(): done, final response is ' + webServiceResponse);
        return webServiceResponse;
    }

    /**
     * Class to manage response of WS
     */
    global class Response {
        webservice List<Portali> portalList = new List<Portali>();
        webservice Error error;
    }

    /**
     * Class to manage Errors
     */
    global class Error {

        webservice String code;
        webservice String description;

        public Error(String code, String description) {
            this.code        = code;
            this.description = description;
        }
    }

    /**
     * Class to manage Portal information
     */
    global class Portali {

        webservice String  iam_id;
        webservice String  descrizione_portale_web;
        webservice String  codice_portale_web;
        webservice String  url_portale_web;
        webservice String  dominio_portale_web;
        webservice Boolean z_flagAnagraficaCompleta;

        public Portali() {
            iam_id                    = '';
            descrizione_portale_web   = '';
            codice_portale_web        = '';
            url_portale_web           = '';
            dominio_portale_web       = '';
            z_flagAnagraficaCompleta  = false;
        }
    }

}