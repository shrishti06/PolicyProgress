
/*------------------------------------------------------------------------
    File        : summary.p
    Purpose     : 

    Syntax      :

    Description : 

    Author(s)   : shrishti.anand
    Created     : Thu Aug 21 10:14:59 IST 2025
    Notes       :
  ----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */

BLOCK-LEVEL ON ERROR UNDO, THROW.

/* ********************  Preprocessor Definitions  ******************** */


/* ***************************  Main Block  *************************** */
USING OpenEdge.Net.HTTP.*.
USING OpenEdge.Net.HTTP.ClientBuilder.
USING OpenEdge.Net.HTTP.IHttpClient.
USING OpenEdge.Net.HTTP.IHttpClientLibrary.
USING OpenEdge.Net.HTTP.IHttpRequest.
USING OpenEdge.Net.HTTP.IHttpResponse.
USING OpenEdge.Net.HTTP.RequestBuilder.
USING OpenEdge.Net.HTTP.Lib.ClientLibraryBuilder.
USING OpenEdge.Net.URI.
USING Progress.Lang.Error.
USING Progress.Json.ObjectModel.JsonObject.
USING OpenEdge.Core.String.

DEFINE VARIABLE httpRequest   AS IHttpRequest   NO-UNDO.
DEFINE VARIABLE httpResponse  AS IHttpResponse  NO-UNDO.
DEFINE VARIABLE uURI          AS URI            NO-UNDO.
DEFINE VARIABLE jsonResponse  AS LONGCHAR       NO-UNDO.
DEFINE VARIABLE policyDetails AS LONGCHAR       NO-UNDO.
DEFINE VARIABLE chReqBody     AS STRING         NO-UNDO.
DEFINE VARIABLE cPolicyDetails  AS CHARACTER      NO-UNDO.

COPY-LOB FROM FILE "policy.json" TO policyDetails.
/* Display the JSON content */
cPolicyDetails = policyDetails.
/*OUTPUT TO "output-log.txt".*/
/*PUT UNFORMATTED cPolicyDetails.*/
/*OUTPUT CLOSE.                  */

/*MESSAGE STRING(cPolicyDetails) VIEW-AS ALERT-BOX.*/
/*RETURN.*/

uURI = URI:PARSE("http://localhost:8080/ai-summary").
chReqBody = NEW STRING(policyDetails).
httpRequest = RequestBuilder:Post(uURI,chReqBody)
                            :ContentType("application/json")
                            :AcceptJson()
                            :Request.
httpResponse = ClientBuilder:Build()
                            :Client
                            :Execute(httpRequest).
IF httpResponse:StatusCode = 200 THEN DO:
    OUTPUT TO summaryResponse.txt.
    PUT UNFORMATTED
        "Status " httpResponse:StatusCode         SKIP   // 200 is all went well
        "ContentType " httpResponse:ContentType   SKIP   // something like application/json or application/x-www-form-urlencoded
        "Response " httpResponse:ContentLength    SKIP   // number of bytes, if you care
    .
    OUTPUT CLOSE.
/*        jsonResponse = httpResponse:Entity:GetText().       */
END.
ELSE DO:
    MESSAGE "Error: " httpResponse:StatusCode " - " httpResponse:StatusReason VIEW-AS ALERT-BOX.
END.
CATCH e AS Error:
    MESSAGE "Exception: " e:GetMessage(1) VIEW-AS ALERT-BOX.
END.
