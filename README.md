# bsptk-Shaders

## Update [12/21/26]
I have archived the repository as the project this originated from has since been abandoned. It is very unlikely if I'll return to this project (the Beat Saber version base is now 8 years old now).

## THESE MAY NOT WORK ON VIVIFY MAPS
Shaders that I've made for BSPTK (Beat Saber Porting Torture Kit). The majority of them were made with Amplify and may contain some internal shader keywords from the project (Ex. `QUEST_CUTOUT`). 

**You can use these shaders with custom models [Ex. Vivify maps, Custom Sabers] though be warned you may run into some problems due to the Beat Saber's modern bloomfog implementation not defining gamma correction. There is some stereo fixing but it doesn't work when tested with 1.39.1.**

### Progress
Every shader used in 0.12.x has been worked on in some way. The fog engine these shaders use aren't 1:1 with 0.12.x but look fairly close with the right settings. BlueNoise isn't implemented.

Some shaders like the ParameticBox shader are omitted since they are decompiled [here.(OpenShaders-0.11.2)](https://github.com/whatdahopper/OpenShaders-0.11.2) 

# Demo
<img width="1576" height="885" alt="Screenshot 2025-07-23 193006" src="https://github.com/user-attachments/assets/b1e98b8b-cb34-4adb-b88c-b6ce27785978" />

# Project Tree
- Modified: Shaders modified from the decompiled AS code.
- Custom: Shaders I recreated from scratch using the AmplifyShaderEditor

# Credits
- [QosmeticsUnityProject](https://github.com/Qosmetics/UnityProject) for slice.cginc
- [BeatSaberShaderTools](https://github.com/whatdahopper/BeatSaberShaderTools) for Bloomfog.cginc
- [AmplifyShaderEditor](https://assetstore.unity.com/packages/tools/visual-scripting/amplify-shader-editor-68570) for the node-based shader editor used for the `Custom` shaders.
