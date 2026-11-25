# Asphalt

Asphalt helps a driver prepare a motor accident insurance claim. A guided Flutter app captures the incident details, the people and vehicles involved, supporting evidence and a final review. It then produces a PDF claim pack that the driver submits through their insurer's existing process.

## Claim journey

1. Start a claim with the accident date, time, location and incident type.
2. Record the vehicles, drivers and other parties involved.
3. Upload accident and damage photographs, witness information and references to dashcam footage.
4. Add police case details and insurer and policy information, and resolve outstanding checklist items.
5. Review the claim, generate the PDF claim pack and mark it ready for submission.

## MVP features

- Each new claim gets a random id and a short reference.
- The home screen lists the claims this phone remembers, and any of them reopens where the driver left off.
- Photographs go to private storage, and dashcam footage is noted by reference.
- A checklist shows missing information before a claim is finalised.
- Claims move through Draft, Ready, Sent and Complete.

## Scope

Asphalt prepares a claim. It does not adjudicate claims, authorise payments or submit claims to insurers, and it has no insurer integrations or claims-staff workflow. A claim pack is a preparation aid, not proof that an insurer received or accepted the claim. The public demo uses fictional data.

## Structure

- `app/` is the Flutter client, which handles presentation and user interaction.
- `backend/` is the Go REST API, a modular monolith that holds the business rules and is deployed on Kubernetes.
- `resources/` holds the original project brief.

## Licence

[MIT](LICENSE)
