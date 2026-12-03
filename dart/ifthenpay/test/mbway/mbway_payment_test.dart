/*
amount
Type:string
required
Example
decimal separator "."

mbWayKey
Type:string
required
Example
assigned by ifthenpay

mobileNumber
Type:string
required
Example
place the country code before the mobile number without any spaces (use '#'' to separate the country code from the mobile number - p.e. 351#912345678)

orderId
Type:string
max length:  
15
required
Example
payment identifier defined by the client (e.g., invoice number, order number, etc.)
maximum length of 15 characters

description
Type:string
max length:  
100
Example
maximum length of 100

email
Type:string
max length:  
100
Example
maximum length of 100 characters

notificationUrl
Type:string
max length:  
500
Example
optional URL that will receive a POST notification with the final status of the payment (paid, declined by the user or expired)
maximum length of 500 characters
for the request format and how to validate it, refer to the guide at https://ifthenpay.com/docs/en/guides/callback/

*/
